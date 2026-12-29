"""
Settings of the FlightPathPlanner.

Loaded from the YAML file returned by `fpp_settings()` (typically `data/fpp_settings.yaml`).
Construct with `FPPSettings(true)` to auto-load from disk, or `FPPSettings()` for defaults.

# Fields
- `log_level::Int64`: logging verbosity (0 = silent, 2 = default).
- `min_depower::Float64`: minimum depower during reel-out [%].
- `max_depower::Float64`: maximum depower during reel-in [%].
- `parking_depower::Float64`: depower level used while parking [%].
- `min_length::Float64`: lower tether-length limit for the reel-in/reel-out cycle [m].
- `max_length::Float64`: upper tether-length limit for the reel-in/reel-out cycle [m].
- `max_height::Float64`: maximum allowed kite height [m].
- `beta_set::Float64`: target elevation angle for the figure-of-eight centre point [°].
- `w_fig::Float64`: half-width of the figure-of-eight pattern [°].
- `psi_dot_max::Float64`: maximum turn rate of the kite [rad/s].
- `r_min::Float64`: minimal turn radius [°].
- `r_max::Float64`: maximal turn radius [°].
- `heading_offset_low::Float64`: heading lead angle before finishing right/left turns [°].
- `heading_offset_int::Float64`: heading lead angle for the turn around the intermediate point [°].
- `heading_offset_high::Float64`: heading lead angle for elevation angles > 47.5° [°].
- `heading_offset_up::Float64`: heading lead angle before finishing the up-turn [°].
- `heading_upper_turn::Float64`: heading above which the upper turn ends [°], at most 180°.
- `k_factor::Float64`: scaling factor for the attractor distance.
- `timeout::Float64`: maximum number of time steps allowed in a single planner state before a forced transition.
- `corr_vec::Vector{Float64}`: elevation-angle correction look-up table (12 entries).
"""
@with_kw mutable struct FPPSettings @deftype Float64
    log_level::Int64 = 2
    min_depower::Float64 =  22 # in percent
    max_depower::Float64 =  40 
    parking_depower::Float64 = 25
    min_length::Float64 = 168.5
    max_length::Float64 = 500
    max_height::Float64 = 500
    beta_set::Float64 = 26.0
    "width of the figure of eight in degrees"
    w_fig::Float64 = 36.0
    psi_dot_max::Float64 = 3.0
    # minimal turn radius in degrees
    r_min = 3.0
    # maximal turn radius in degrees
    r_max = 4.5
    "degrees, before finishing the right and left turns"
    heading_offset_low::Float64 = 22.0
    "dito, for the turn around the intermediate point"
    heading_offset_int::Float64 =  32.0
    "dito, for elevation angles > 47.5 degrees"
    heading_offset_high::Float64 = 54.0
    "degrees, before finishing the up-turn"
    heading_offset_up::Float64 = 60.0
    heading_upper_turn::Float64 = 25.0
    k_factor::Float64 = 1.0
    timeout::Float64 = 145
    corr_vec::Vector{Float64} = [24.02, 36.08, 32.70, 25.40, 19.85, 16.13, 13.55, 11.42, 9.32, 7.38, 5.58, 3.84]
end

StructTypes.StructType(::Type{FPPSettings}) = StructTypes.Mutable()

function update(fpps::FPPSettings)
    config_file = joinpath(get_data_path(), fpp_settings())
    if Sys.iswindows()
        config_file = replace(config_file, "/" => "\\")
    end
    if ! isfile(config_file)
        println("Warning: $config_file not found, using default settings.")
        return
    end
    dict = YAML.load_file(config_file)
    sec_dict = Dict(Symbol(k) => v for (k, v) in dict["fpp_settings"])
    StructTypes.constructfrom!(fpps, sec_dict)
    if fpps.heading_upper_turn > 180
        error("heading_upper_turn is $(fpps.heading_upper_turn)° in $config_file, but has to be at most 180°. " *
              "Since KiteControllers 0.6 the heading is positive to the right: use 360° minus the old value, " *
              "$(360 - fpps.heading_upper_turn)°.")
    end
    default_len = length(FPPSettings().corr_vec)
    if length(fpps.corr_vec) < default_len
        append!(fpps.corr_vec, zeros(default_len - length(fpps.corr_vec)))
    end
end

function FPPSettings(update)
    fpp = FPPSettings()
    if update
        KiteControllers.update(fpp)
    end
    fpp
end

function save_corr(corr_vec::Vector{Float64})
    config_file = joinpath(get_data_path(), fpp_settings())
    if Sys.iswindows()
        config_file = replace(config_file, "/" => "\\")
    end
    if !isfile(config_file)
        @error "save_corr: config file not found: $config_file"
        return
    end
    lines = KiteUtils.readfile(config_file)
    if isempty(corr_vec)
        vec_str = "[]"
    else
        last_nonzero = something(findlast(!iszero, corr_vec), length(corr_vec))
        trimmed = corr_vec[1:last_nonzero]
        vec_str = "[" * join(round.(trimmed, digits=2), ", ") * "]"
    end
    result = String[]
    for line in lines
        if startswith(lstrip(line), "corr_vec")
            indent = line[1:end-length(lstrip(line))]
            push!(result, indent * "corr_vec: " * vec_str)
        else
            push!(result, line)
        end
    end
    KiteUtils.writefile(result, config_file)
end