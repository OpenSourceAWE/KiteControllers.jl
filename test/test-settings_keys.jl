# activate the test environment if needed
using Pkg
if dirname(Pkg.project().path) != @__DIR__
    Pkg.activate(@__DIR__)
end
using Test, KiteControllers, YAML

# KiteUtils silently ignores keys that are not a field of Settings
@testset "tether keys of $file" for file in ("settings.yaml", "settings_hydra20.yaml",
                                            "settings_hydra20_600.yaml", "settings_hydra20_920.yaml")
    tether = YAML.load_file(joinpath(dirname(@__DIR__), "data", file))["tether"]
    @test haskey(tether, "axial_damping")
    @test haskey(tether, "axial_stiffness")
    @test all(key -> hasfield(Settings, Symbol(key)), keys(tether))
end
nothing
