# activate the test environment if needed
using Pkg
if dirname(Pkg.project().path) != @__DIR__
    Pkg.activate(@__DIR__)
end
using Test, KiteControllers, YAML
_old_data_path = KiteUtils.get_data_path()
try
    KiteUtils.set_data_path("")

    @testset "FPPSettings defaults" begin
        fpps = FPPSettings()
        @test fpps.log_level          == 2
        @test fpps.min_depower        ≈ 22.0
        @test fpps.max_depower        ≈ 40.0
        @test fpps.parking_depower    ≈ 25.0
        @test fpps.min_length         ≈ 168.5
        @test fpps.max_length         ≈ 500.0
        @test fpps.max_height         ≈ 500.0
        @test fpps.beta_set           ≈ 26.0
        @test fpps.w_fig              ≈ 36.0
        @test fpps.psi_dot_max        ≈ 3.0
        @test fpps.r_min              ≈ 3.0
        @test fpps.r_max              ≈ 4.5
        @test fpps.heading_offset_low  ≈ 22.0
        @test fpps.heading_offset_int  ≈ 32.0
        @test fpps.heading_offset_high ≈ 54.0
        @test fpps.heading_offset_up   ≈ 60.0
        @test fpps.heading_upper_turn  ≈ 25.0
        @test fpps.k_factor           ≈ 1.0
        @test fpps.timeout            ≈ 145.0
        @test length(fpps.corr_vec)   == 12
        @test fpps.corr_vec[1]        ≈ 24.02
        @test fpps.corr_vec[end]      ≈ 3.84
    end

    @testset "FPPSettings mutable" begin
        fpps = FPPSettings()
        fpps.beta_set  = 30.0
        fpps.k_factor  = 1.5
        @test fpps.beta_set ≈ 30.0
        @test fpps.k_factor ≈ 1.5
    end

    @testset "FPPSettings load from YAML" begin
        # Load data/fpp_settings.yaml of this repository. Its corr_vec is rewritten by
        # save_corr (e.g. in examples/learn_corrections.jl), so compare with the file.
        data_path = joinpath(dirname(@__DIR__), "data")
        config_file = joinpath(data_path, "fpp_settings.yaml")
        @test isfile(config_file)
        old_project = KiteUtils.PROJECT
        try
            KiteUtils.set_data_path(data_path)
            KiteUtils.PROJECT = "system.yaml"
            fpps = FPPSettings(true)
            dict = YAML.load_file(config_file)["fpp_settings"]
            for (key, value) in dict
                if key == "corr_vec"
                    @test fpps.corr_vec[1:length(value)] ≈ value
                else
                    @test getfield(fpps, Symbol(key)) ≈ value
                end
            end
            # the file differs from the defaults, so the values must come from the file
            @test fpps.beta_set ≈ 24.0
            @test fpps.k_factor ≈ 1.2
        finally
            KiteUtils.PROJECT = old_project
            KiteUtils.set_data_path("")
        end
    end

    @testset "FPPSettings corr_vec padding" begin
        # Verify that a short corr_vec loaded from YAML is padded with trailing
        # zeros up to the default length, and that the original values are preserved.
        mktempdir() do tmpdir
            open(joinpath(tmpdir, "system.yaml"), "w") do f
                println(f, "system:")
                println(f, "    fpp_settings: \"fpp_settings.yaml\"")
            end
            open(joinpath(tmpdir, "fpp_settings.yaml"), "w") do f
                println(f, "fpp_settings:")
                println(f, "    corr_vec: [1.0, 2.0, 3.0]")
            end
            old_project = KiteUtils.PROJECT
            try
                KiteUtils.set_data_path(tmpdir)
                KiteUtils.PROJECT = "system.yaml"
                fpps = FPPSettings(true)
                default_len = length(FPPSettings().corr_vec)
                @test length(fpps.corr_vec) == default_len
                @test fpps.corr_vec[1] ≈ 1.0
                @test fpps.corr_vec[2] ≈ 2.0
                @test fpps.corr_vec[3] ≈ 3.0
                for i in 4:default_len
                    @test fpps.corr_vec[i] ≈ 0.0
                end
            finally
                KiteUtils.PROJECT = old_project
            end
        end
    end

    @testset "FPPSettings rejects heading_upper_turn of the old convention" begin
        mktempdir() do tmpdir
            write(joinpath(tmpdir, "system.yaml"), "system:\n    fpp_settings: \"fpp_settings.yaml\"\n")
            write(joinpath(tmpdir, "fpp_settings.yaml"), "fpp_settings:\n    heading_upper_turn: 335.0\n")
            old_project = KiteUtils.PROJECT
            try
                KiteUtils.set_data_path(tmpdir)
                KiteUtils.PROJECT = "system.yaml"
                @test_throws "use 360° minus the old value, 25.0°" FPPSettings(true)
            finally
                KiteUtils.PROJECT = old_project
            end
        end
    end

    @testset "save_corr rewrites corr_vec and preserves other settings" begin
        mktempdir() do tmpdir
            open(joinpath(tmpdir, "system.yaml"), "w") do f
                println(f, "system:")
                println(f, "    fpp_settings: \"fpp_settings.yaml\"")
            end
            yaml_content = """
fpp_settings:
    beta_set: 26.0
    w_fig: 36.0
    corr_vec: [0.0, 0.0, 0.0]
"""
            write(joinpath(tmpdir, "fpp_settings.yaml"), yaml_content)
            old_project = KiteUtils.PROJECT
            try
                KiteUtils.set_data_path(tmpdir)
                KiteUtils.PROJECT = "system.yaml"

                new_vec = [1.5, 2.5, 3.5, 0.0]
                KiteControllers.save_corr(new_vec)

                # File must still be parseable
                dict = YAML.load_file(joinpath(tmpdir, "fpp_settings.yaml"))
                @test haskey(dict, "fpp_settings")

                # corr_vec must reflect the saved values (trailing zero trimmed)
                saved = dict["fpp_settings"]["corr_vec"]
                @test length(saved) == 3
                @test saved[1] ≈ 1.5
                @test saved[2] ≈ 2.5
                @test saved[3] ≈ 3.5

                # Other settings must be preserved verbatim
                @test dict["fpp_settings"]["beta_set"] ≈ 26.0
                @test dict["fpp_settings"]["w_fig"]    ≈ 36.0
            finally
                KiteUtils.PROJECT = old_project
            end
        end
    end
finally
    KiteUtils.set_data_path(_old_data_path)
end
nothing
