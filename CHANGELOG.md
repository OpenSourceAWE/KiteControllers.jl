# Changelog

## Unreleased
### Changed
- the examples and the tests need KiteViewers 0.8.1, which shows the heading and the course from -180° to 180°; the default manifests are updated
- `autopilot.jl`, `minipilot.jl` and `minipilot_12.jl` do not use Makie directly any more, so they also run with `KiteViewersClient`, which draws in a separate process.
- the statistics window of `autopilot.jl` shows each unit directly after its value

## KiteControllers v0.6.0 - 2026-12-29
### Changed
- BREAKING: the flight path planner, the flight path controller and `SystemStateControl` take the heading and the course in the right-handed convention of KiteUtils 0.15 and KiteModels 0.15: zero towards zenith, positive to the right as seen from the ground station, the opposite sign of before. Fed that convention, they fly the same figure of eight and park the same way as before. Code that passes its own heading or course to `on_new_systate`, `on_new_data` or `calc_steering(ssc; heading)` negates it.
- BREAKING: `heading_upper_turn` in `FPPSettings` and in `data/fpp_settings*.yaml` is 25° instead of 335°: the upper turn ends once the heading lies between it and 180°. A settings file of your own that sets it takes 360° minus its old value. A file with a value above 180° is rejected with an error that names the new value.
- the examples that compute the heading themselves call `calc_heading(kps)` of KiteModels 0.15, which has no `neg_azimuth` keyword; they now steer on the geometric heading instead of one computed at the negated azimuth
- the parking controller of `examples/parking_controller.jl` takes the heading and its set value positive to the right and returns the steering of the kite model directly; its reference values are re-derived for that sign, and `test_calc_steering` passes again (its turn rate and steering references were stale)
- KiteUtils 0.15, WinchControllers 0.6.7 and WinchModels 0.3.15 are required; the examples and the tests need KiteModels 0.15
- `plot_control` and `plot_control_II` plot `psi` and `chi` with the sign of the log, so that they can be compared with `chi_set`. Logs written with KiteUtils 0.14 or older have the old sign and look mirrored; this includes the two logs in the folder `data`, see `data/README.md`

### Fixed
- `bin/install` updates only the General registry and no longer fails if another registry in the Julia depot, e.g. a private one, cannot be reached; if the update of General fails, it prints a warning and continues with the local copy

## KiteControllers v0.5.0 - 2026-12-27
### Added
- the winch model in Matlab: `examples/autopilot_matlab.jl` runs the autopilot with the `MatlabMachine`, the folder `examples/matlab` contains the Matlab function, tests, a comparison of full power cycles and `winch_example.m`, which needs no Julia, and the documentation has a new page about it. The Julia scripts need Matlab R2020b or newer
- option `--nosysimage` of `bin/run_julia`, to work on development versions of packages that are part of the system image
- experimental support for Julia 1.14 (compat bounds, default manifest, `bin/create_sys_image` and a CI job on Linux that may fail without failing the workflow)

### Changed
- the examples and tests need KiteModels 0.14, and the default manifests are updated to the latest package versions. In four flights of 1000 s each, the average reel-out power changed by less than 0.1 %
- `bin/create_sys_image` can be called from any directory. If the active Julia version is not supported, it installs Julia 1.13 for the build and no longer changes the juliaup default; a version requested with `--version` that is not supported is an error

### Removed
- BREAKING: support for Julia 1.12 (compat bounds, default manifest, `bin/create_sys_image`, `bin/autopilot` and the CI jobs); Julia 1.13 or newer is required

### Fixed
- `bin/install -i` did not find a supported Julia version that belongs to a juliaup channel with another name, e.g. `release` or `1.14+opt`, and offered to install the pre-release Julia 1.14; it now offers the newest released version
- `bin/update_default_manifests` stopped with "no Julia 1.14 on this machine" if Julia 1.14 is only installed as juliaup channel `1.14+opt`; it now uses `<version>+opt` if there is no channel `<version>`
- the unit damping and the unit spring constant of the tether in the four `data/settings*.yaml` files were ignored, because the keys still had the old names `damping` and `c_spring`; the default values of KiteUtils, which are the same, were used instead. The keys are now `axial_damping` and `axial_stiffness`. Rename them in your own copies of these files, too, otherwise changes of these values have no effect

## KiteControllers v0.4.2 - 2026-10-24
### Changed
- the plot functions of the examples (before `examples/plot_functions.jl` and `examples/plot_helpers.jl`) moved to the new local package KitePlots in `lib/KitePlots`, which is part of the system image. Defined in `Main`, they could not be stored in it: the first plot of a log, e.g. with the OK button next to `plot_main` in the autopilot, took about 20 s to compile, mostly for the very large log type. The system image has to be created again with `bin/create_sys_image`
- the plot functions that take a log lost their leading underscore and are public in KitePlots, e.g. `KitePlots.plot_main(log)` instead of `_plot_main(log)`; the variants `_plot_elev_az_n`, `_plot_side_view_n` and `_plot_front_view_n` became an optional argument `cycle_number` of `plot_elev_az`, `plot_side_view` and `plot_front_view`
- the precompile script of the system image also calls `plot_power` without `energy`, as the autopilot does; before, its first plot took about 5 s to compile
- `bin/update_default_manifests` accepts the path dependency KitePlots, as it does KiteControllers itself
- `examples/autopilot.jl` creates the 3D viewer with `px_per_unit=1.0` (new constant `PX_PER_UNIT`); at 2.0, the replay with 12x speed missed its 12.5 ms deadline 6-9 % of the time on a laptop, at 1.0 it misses none
- `examples/autopilot.jl` no longer causes JETLS warnings: fields of `KiteApp` and the menus of the viewer, which can be `nothing`, are read with type assertions or with the new accessors `viewer()`, `viewer_menu(name)`, `viewer_t_sim()` and `viewer_btn_OK()`

### Fixed
- `install_examples()` copies the local package KitePlots to `lib/KitePlots` and adds it with `Pkg.develop`; before, `examples/autopilot.jl`, `examples/plots.jl` and `examples/batch_plot.jl` failed in an installation from the registry with "Package KitePlots not found"
- `bin/install` failed in a new, empty Julia depot with "no registries have been installed"; it now adds the General registry if no registry exists, and otherwise updates the registries
- `bin/update_default_manifests` failed under Julia 1.12 with a `KeyError` in the precompilation; it now loads Pkg before activating the project
- `bin/create_sys_image` precompiles Revise only if it is installed, because `bin/install -y` no longer installs it in the global environment

## KiteControllers v0.4.1 - 2026-10-22
### Changed
- on macOS, `create_sys_image` counts twice the free disk space (minus 5 GB) as swap, because macOS writes compressed memory to its swap files (measured: 2.5 : 1); a Mac with 8 GB of RAM now needs about 16 GB of free disk space instead of 27 GB
- `bin/create_sys_image` checks the memory and chooses the number of image threads (`JULIA_IMAGE_THREADS`) with the same rules as Tethers.jl and KiteModels.jl, documented in `docs/sysimage.md`: it stops if RAM + swap (Windows: maximum pagefile size, macOS: free disk space) is less than 30 GB, or if the RAM is less than 15 GB (macOS: 7 GB); it uses one thread if RAM + swap is less than 34 GB, two threads with less than 27 GB of RAM, and otherwise half the CPU threads, at most 16. Before, it used one thread with less than 27 GB of RAM and did not check the swap
- `bin/create_sys_image` checks the memory before anything else, so that a machine with too little memory fails right away
- `bin/create_sys_image` precompiles Profile with the system image if KaimonGate is installed, because KaimonGate loads Profile in interactive sessions; before, `bin/run_julia` precompiled Profile when it was first started with a new system image
- `bin/create_sys_image` no longer passes `--heap-size-hint=8000M`; it only limited the Julia process that drives PackageCompiler, not the processes where the peak memory demand occurs
- `bin/install` without parameters asks nothing and changes nothing outside the repository and the Julia depot; steps that fail now stop the script. The Julia version dialog, the alias `jl`, the global Revise installation and the optional precompilation of the test and docs environments moved to the new option `-i`. The options `--update`, `--tests`, `--no-tests` and `--version` were removed; `bin/update_default_manifests` no longer needs them
- `bin/run_julia` meets the documented behaviour of the repository scripts: it has `-h`/`--help`, loads Revise only if it is available, defines `menu()` as documented in the README, and passes all arguments to Julia (before, only a script name was accepted). A `.jl` file as first argument is still run without REPL, as `bin/batch_pilot` and `bin/batch_plot` need
- `bin/run_julia` no longer sets `MPLBACKEND` and `NO_MTK`

## KiteControllers v0.4.0 - 2026-10-18
### Changed
- BREAKING: the examples and tests now require KiteModels 0.13 (compat bounds in `examples/Project.toml` and `test/Project.toml`). Its `SysState(s)` stores the spring forces of `n_springs(s)` segments, so `examples/autopilot.jl`, `examples/batch_pilot.jl`, `examples/learn_corrections.jl` and `test/test_fpc_low_right.jl` create their `Logger` with `segments=n_springs(kps4)`
- compat extended to NLsolve 5 (`Project.toml` and `test/Project.toml`), which KiteModels 0.13 allows; it is only used once WinchControllers also allows NLsolve 5 (from WinchControllers 0.6.5)
- BREAKING: requires WinchControllers 0.6.5 (`Project.toml`); WinchControllers 0.5 and 0.6.0 - 0.6.4 are no longer supported
- `bin/update_default_manifest` was replaced by `bin/update_default_manifests`, which updates the default manifests for Julia 1.12 and 1.13 in one run, without asking questions
- `bin/install` accepts the Julia version as parameter (`--version 1.12`, `--version 1.13`, `+1.12` or `+1.13`); it then uses this version without asking and without changing the juliaup default
- `bin/create_sys_image` builds the system image for the native CPU also on Julia 1.13 (`cpu_target="native"`), which needs less than half the memory and time
- `bin/create_release` was renamed to `bin/release`

### Removed
- `examples/CondaPkg.toml` (left over from ControlPlots; MakieControlPlots does not need Python)

## KiteControllers v0.3.1 - 2026-10-16
### Fixed
- `install_examples()` failed on Julia 1.13 with `Unknown package: DiffEqBase`, because the auto-precompilation of `Pkg.add` cannot handle indirect dependencies that change their version. It now adds all packages in one `Pkg.add` call with auto-precompilation disabled and calls `Pkg.precompile()` afterwards

## KiteControllers v0.3.0 - 2026-10-12
### Changed
- compat extended to KiteUtils 0.12 and 0.13 and WinchControllers 0.6
- BREAKING: the examples and tests now require KiteModels 0.12, KiteViewers 0.7 and therefore KiteUtils 0.13, whose `SysState` stores orientations in the `KA` convention and no longer has the fields `roll`, `pitch` and `yaw` (compat bounds in `examples/Project.toml` and `test/Project.toml`)
- the examples and tests no longer pass the deprecated `init!` keywords `delta` and `stiffness_factor`; `examples/autopilot.jl` initializes the kite with `trim=true`
- `examples/autopilot.jl` and `examples/batch_pilot.jl` compute the yaw angle with `euler_KS(sys_state.orient)`, because `SysState` no longer has a `yaw` field
- `test/runtests.jl` keeps the result of the test run in the variable `ts`
- `bin/update_default_manifest` no longer changes the default Julia version of juliaup; it selects the Julia version with `JULIAUP_CHANNEL` instead. The Julia version can be passed as a command-line parameter (`1.12` or `1.13`) to skip the dialog
- `bin/install` (and therefore `bin/update_default_manifest`) deletes the custom system image only if `Manifest-v1.x.toml` has changed, or if the script fails before the manifests are compared
- the plot functions are no longer defined twice in `examples/plots.jl` and `examples/batch_plot.jl`; both now use the shared implementation in `examples/plot_functions.jl` and `examples/plot_helpers.jl`

### Fixed
- `examples/parking_1p.jl` no longer converts the orientation with `quat2viewer` before calling `update_system`, which now does this itself and no longer accepts the keyword `ned`
- `test/test-kiteobserver.jl` builds its `SysState` with `SysState(P)` instead of the removed constructor `SysState{P}()`

## KiteControllers v0.2.31 - 2026-10-11
### Added
- support for Julia 1.13 (compat bounds, CI matrix, default manifest, and the `bin/install`, `bin/update_default_manifest` and `bin/create_sys_image` scripts)
- test `test/test-steady_state.jl` that checks that the initial steady state converges (without solver warnings) for all projects in `data/` and for the settings used by the other examples of the menu
- `--tests` / `--no-tests` command-line options to `bin/install`; when neither is given and `-y`/`--yes` is not set, the script now asks interactively whether to instantiate and precompile the test project
- `bin/count_loc` script to report lines of code via `scc`
- `bin/create_release` script to post release notes from `CHANGELOG.md` to the JuliaRegistrator issue

### Changed
- `bin/install` no longer runs the test suite and no longer instantiates the test project by default (also with `-y`); use `--tests` or answer yes to the prompt to instantiate and precompile it
- `bin/update_default_manifest` now instantiates the test project and runs the test suite before updating the default manifest
- `bin/update_default_manifest` now checks that all dependencies are released versions (no git branches or local paths) before updating the default manifest
- `bin/install` no longer instantiates the `docs` project (removed the `docs` resolve/precompile/instantiate steps)
- `bin/run_julia` now launches Julia with `--project=examples` by default instead of the top-level project
- Updated default manifest for Julia 1.12

### Fixed
- the hydra20_426 simulation of `examples/autopilot.jl` failed on Julia 1.13 (`AssertionError: height > -1000`): when the winch passed through zero speed, its brake engaged and the reel-out speed ran away. The minimal winch speed `v_min` is now `0.1` m/s, as in `batch_pilot.jl`, instead of `0.15` m/s. The underlying problem (the winch state is updated on every residual evaluation of the solver) is fixed in WinchModels 0.3.12 and KiteModels 0.11.19
- `examples/autopilot.jl` and `examples/batch_pilot.jl` now stop with a clear error message if the initial steady state cannot be found, instead of failing later with `FieldError: type Nothing has no field t`

### Removed
- support for Julia 1.11 (compat bounds, CI matrix, `Manifest-v1.11.toml.default`, and the `bin/install`, `bin/update_default_manifest`, `bin/create_sys_image` and `bin/autopilot` scripts)
- `bin/setup_env` and all references to it (it was only needed for ControlPlots.jl); `copy_bin()` no longer copies it
- Kaimon gate integration from `bin/run_julia`
- `CondaPkg` dependency from `examples/Project.toml`

## KiteControllers v0.2.30 - 2026-06-21
### Fixed
- Added missing `FFMPEG_jll` dependency to `install_examples()` to prevent errors when running `autopilot.jl`

### Changed
- Increased plot sizes (`ysize`) in `batch_plot.jl` from 10 to 16 (control/fpc plots) and from 10 to 14 (winch plots) for better readability

## KiteControllers v0.2.29 - 2026-06-21
### Changed
- **Switched from ControlPlots to MakieControlPlots** across all examples, tests, and scripts. Main advantages: Less installation issues,
easy adaptation of GUI possible, faster 2D animations
- Removed `bin/install_controlplots` script (no longer needed — MakieControlPlots uses matplotlib via CondaPkg or system install)
- Updated `bin/install` to check for MakieControlPlots instead of ControlPlots; removed macOS QtAgg/matplotlib installation logic
- Updated CI workflow
- Disabled inline type hints in JETLS configuration
- Added type annotations (`::FPPS`, `::SystemState`) to switch functions in `flightpathplanner2.jl` and `systemstatecontrol.jl` to fix JETLS warnings
- Updated default manifests

## KiteControllers v0.2.28 - 2026-05-14
### Added
- `--update`, `--yes`, `--help` command-line options to `bin/install`
- `CondaPkg.toml` for managing matplotlib and pyqt via CondaPkg/pixi
- `JULIA_PYTHONCALL_EXE` environment variable in `setup_env` pointing to CondaPkg Python
- CondaPkg directories to `.gitignore`

### Changed
- switched from PyCall/PyPlot to PythonCall/CondaPkg for ControlPlots (bump ControlPlots to 0.3). Main advantage: The plotting library is now thread-safe.
- `bin/install_controlplots` now uses CondaPkg instead of Conda/PyCall; default backend changed to CondaPkg
- `bin/install`: added `--update` mode that removes manifests and runs `Pkg.update()`
- `bin/install`: improved error handling with automatic retry on resolve failures
- `bin/install`: passes `--yes` flag to `install_controlplots` in non-interactive mode
- `bin/setup_env`: improved OpenSSL handling (use LD_LIBRARY_PATH instead of force-preloading libcrypto)
- `bin/setup_env`: added libexpat handling for CondaPkg/pixi Python 3.13+
- `bin/setup_env`: suppress verbose CondaPkg logs by default
- `bin/run_julia`: use `-t auto` instead of `-t 1` to utilize all CPU threads
- `bin/create_sys_image`: removed Python/matplotlib detection (no longer needed with CondaPkg)
- updated default manifests

### Fixed
- fixed OpenSSL symbol mismatch by not force-preloading libcrypto in launcher wrappers

## KiteControllers v0.2.26 - 2026-05-04
### Changed
- improved `bin/install` script
- parking examples (`parking_4p.jl`, `parking_wind_dir.jl`) now work with 9% wind turbulence
- added elevation and force plots to `parking_wind_dir.jl`
- updated default manifests

### Fixed
- fixed OpenSSL issue in `bin/setup_env`
- fixed `bin/run_julia` for Julia 1.11

## KiteControllers v0.2.25 - 2026-05-03
### Added
- the functions `set_default_turbulence` and `get_default_turbulence`
- the menu entry `set_turbulence`
- the script `bin/install_kaimon_database`
- the documentation page `projects.md`
- the test `test-default_turbulence.jl`
- `run_julia` uses `Revise` now by default; Revise must be installed globally

### Changed
- the example `parking_wind_dir` and all other relevant examples now use the default turbulence
- the install script now installs Revise globally
- added `default_turbulence` to `gui.yaml`

### Fixed
- fixed a typo in `docs/src/projects.md`
- fixed a warning in `examples/parking_wind_dir.jl`

## KiteControllers v0.2.24 - 2026-05-02
### Added
- the function `menu_learning()` and the script `menu_learning.jl`
- the page `Learning Control` to the documentation
- the script `mwe_06.jl` for listing the exported symbols
- the script `select_project` to provide an interactive way to select the active project

### Changed
- the file `kiteobserver.jl`. It uses now a different method to determine the average elevation of a figure of eight.
- the script learning.jl was renamed to learn_corrections.jl
- the script now stores the corrections directly in the yaml file of the flight path planner
- it has better error handling and is much more robust

## KiteControllers v0.2.23 - 2026-04-27
### Fixed
- updated TagBot.yml

## KiteControllers v0.2.22 - 2026-04-27
### Fixed
- the script `autopilot` did not use the renamed system image

## KiteControllers v0.2.21 - 2026-04-26
### Changed
- improved `install` script to do a complete installation also with Julia 1.11
- improved `create_sys_image` script to use less memory on Julia 1.12 and to suppress one warning
- bump KiteModels to 0.11.8: This version provides full turbulence support
- bump KiteUtils to 0.11.7
- default is now 100% turbulence relative to Cabauw, NL for 6 m/s wind speed
. reduced default order of solver from 4 to 3 to improve stability
### Fixed
- decreased v_min to 0.10 m/s (the speed when the brake gets released) to fix sporadic winch controller failures
- initial state of hydra20_426.yml

## KiteControllers v0.2.20 - 2026-03-15
### Changed
- fixed new JETLS warnings, also in the tests
- improved script `test_flightpathcontroller1.jl`, added unit tests
- improved the `plot_timing`, it now shows a line at the real-time limit
- improve documentation
- bump ControlPlots to 0.2.14 to fix an MacOS bug
- bump KiteViewers to 0.5.2 to avoid GUI artifact when starting the autopilot
- add shutdown guard to avoid showing a 2D plot when closing the `autopilot.jl` window
- re-wrote the script update_default_manifest
### Added
- support for MacOS
- the script `test/test_menu.jl` for running manual controller tests

## KiteControllers v0.2.19 - 2026-03-12
### Changed
- TestEnv is not used any more
- use subprojects
- add `.JETLSConfig.toml.default` for new linter
- fix all JETLS warnings
- update packages; the performance increased a lot
- bump KiteUtils to 0.11.4
- the `run_julia` script accepts now a script name as parameter
- improve script `install`
- improved installation instructions
- documented more functions of `FlightPathPlanner`
- the examples `tune_1p.jl` and `tune_4p.jl` where updated. They now use the NOMAD optimizer.
- the performance improved by a factor of about 7. The GUI can now 24x real-time.
  In batch mode, 180x realtime can be achieved

### Added
- add `Documenter.jl` based documentation
- add script `batch_pilot.jl` for simulating a set of projects
- add Bash script `batch_pilot` as driver for `batch_pilot`. It supports the --help command. It can run 180x realtime.
- add Bash script `batch_plot` to plot the results and calculate statistics. It supports the --help command.
- add Bash script `jetls` to run the static code analysis
- add Bash script `jetls_examples` to run the static code analysis on the files in the `examples` folder.

## KiteControllers v0.2.18 2025-07-14
### Changed
- update KiteModels to 0.9.0; this version supports turbulent wind fields
### Fixes
- fix broken dependencies (KiteUtils)

## KiteControllers v0.2.17 2025-06-20
### Changed
- remove all code related to the winch controller and use the package WinchControllers instead
- bump KiteUtils and KiteModels
- update yaml files for new version of KiteUtils

## KiteControllers v0.2.16 2025-05-13
### Added
- the function `install_examples()`

## KiteControllers v0.2.15 2025-05-12
### Fixed
- `plot_main` had wrong labels
### Added
- add `yaw_rate` and `steering` to AoA plot
### Changed
- remove outdated example `tune_4p.jl` from menu
- the script create_sys_image now checks if the current Julia version is too old
- bump KiteUtils to 0.10.5
- bump KiteModels to 0.7.3

## KiteControllers v0.2.14 2025-04-22
### Fixed
- disable multithreading in `run_julia` to avoid crashes related to PyPlot
### Changed
- update the script `create_sys_image` to support both Julia 1.10 and Julia 1.11
- add Aqua.jl for quality insurance
- remove unused dependencies found by Aqua
- bump KiteUtils to 0.10.3
- bump KiteModels to 0.7

## KiteControllers v0.2.13 2025-01-22
### Fixed
- add new version of `FFTW` as dependency to fix Windows issue

## KiteControllers v0.2.12 2025-01-21
- change the point `zenith` to 79° elevation, 0° azimuth
- change the initialization in autopilot.jl to work better for high wind speeds

## KiteControllers v0.2.11 2025-01-16
### Changed
- use KiteModels v0.6.14, which defines the azimuth angle and the orientation differently and make the controllers and examples work with the new definitions
- bump `KiteUtils` to v0.9.6 The new version has new fields in the `SysState` struct that are used for logging.
- the constructor `SystemStateControl()`now needs the additional parameter `v_wind`
- the constructors `WCSettings()`, `FPCSettings()` and `FPPSettings()` now have the new argument `update`. If true,
  then the settings are loaded from the corresponding `yaml` file.
- do not use the function `update_sys_state!()` any longer because it is buggy
- reexport KiteUtils
- when executing `bin/run_julia`, always execute `using KiteControllers` before displaying the REPL
- make use of the environment variable "USE_V9"; if set, use a different (proprietary) settings file
- improve example `parking_wind_dir.jl`
### Fixed
- fixed logging of the height and X, Y and Z
- plotting of the height is fixed in `autopilot.jl`
### Added
- the menu with the examples can now started by typing `menu()`
- add the script `parking_wind_dir.jl` that tests the parking controller when the wind direction is changing
- add the script `parking_controller.jl` which implements a dual-loop parking controller. The inner loop controls the turn rate. It has an excellent performance.
- add the script `test/menu.jl` which allows to execute the manual tests, that display plots and fix the tests

## KiteControllers v0.2.10 - 2024-09-07
### Changed
- the script `create_sys_image` is now installing matplotlib if required
- removed calls to se() to be sure the correct settings from the variable set are used
- fixed the wrong polars in the yaml settings for the 20 m² kite
- use the new, correct methods for calculating the polars in autopilot.jl
- added the new fields needed for the new winch controller release
- bump KiteUtils to 0.7.9
- bump KiteModels to 0.6.6
### Fixed
- fix all failing test scripts
- fix most of the example, and the script `menu.jl`to run the examples interactively

## KiteControllers v0.2.9 - 2024-08-07
### Changed
- bump KiteUtils to 0.7.4
- bump KiteModels to 0.6.3
- fix some examples and the script `create_sys_image`
- explain different installation methods in README.md

## KiteControllers v0.2.8 - 2024-07-28
### Changed
- bump KiteUtils to 0.7.2
- bump WinchModels to 0.3.2
- bump KiteViewers to 0.4.16
- adapt WinchController to new WinchModel interface
- fix tests

## KiteControllers v0.2.7 - 2024-07-12
### Fixed
- fix control_plot on Windows (added sleep)
- fix cycle counting in FPP
### Added
- add function plot_timing2()
- add lower limit for C2 of 2.0
### Changed
- bump KiteViewers.jl to 0.4.14
- upgrade GLFW to latest version (the original issue is fixed now)

## KiteControllers v0.2.6 - 2024-07-02
### Changed
- downgrade GLFW_jll to fix an issue on Ubuntu 24.04 and on Mac
### Added
- add section kps4-3l to all settings files to be compatible with the latest KiteUtils package

## KiteControllers v0.2.5 - 2024-06-26
### Added
- copyright disclaimer from TU Delft
### Changed
- fix #35, save the default log file in the output folder

## KiteControllers v0.2.4 - 2024-06-18
### Changed
- add the field `corr_vec` to all `fpp_settings_xxx.yaml` files
- modify `kiteobserver.jl` to use this correction vector
- the projects `hydra10_951` and `hydra20_600` `hydra20_920` work correctly now; key change: set k_c2_high to 6.0
- new plot control_plot_II
- remove compatibility with Julia 1.9, version 1.10 is the only supported version now

## KiteControllers v0.2.3 - 2024-05-06
### Changed
- use 60 Hz refresh rate for 3x, 6x, 9x and 12x time lapse
- refactoring: add type KiteApp to the script autopilot.jl
- make use of log_level settings, print a lot less for log_level=0
- refactoring: split `flightpathplanner.jl` in `flightpathplanner.jl` and `flightpathcalculator.jl`
- created the simplified components `flightpathplanner2.jl` and `flightpathcalculator2.jl`;  
  they are easier to understand and contain a lot less hard-coded constants

### Added
- adapt time_lapse according to menu selection
- adapt text_mod such that the text update rate stays constant
- make it possible to change `t_sim` using the GUI
- add the plots `plot_elev_az2` and `plot_side_view2` that omit the first power cycle
- add the plots `plot_elev_az3`, `plot_side_view3` and `plot_front_view3` that omit the first two power cycles
- add the plot `aerodynamics` that plots the lift-over-drag of the kite
- add time series of `fig8` to `plot_control`
- add the file `kiteobservers.jl` which provides the type `KiteObserver` and methods to determine deviations from the desired flight path
- add the script `learning.jl` that provides the method `train()` that implements iterative learning of a vector of flight path corrections

## KiteControllers v0.2.2 - 2024-03-29
### Changed
- the new, pure Julia solver DFBDF is now the default. It is on average 4 times faster, uses only half the memory and is much more stable. In my tests, for rel\_tol $=0.0005$ the solver induced error of the peak tether force and the harvested energy was always $<0.1$%.

### Added
- the example `autopilot.jl` was vastly improved
- a menu with 6 pre-defined plots was added to the GUI
- a statistics dialog was added to the menu
- saving and loading of log files added to the menu
- a second menu was added that allows to change the tolerance of the solver
