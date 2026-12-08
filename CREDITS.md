# Credits and third-party notices

MarsMatch is an educational project. This file records the external data source and software libraries identified in the current repository. It is not a substitute for the license texts or notices distributed by each dependency.

## Data

- **NASA POWER** provides the monthly gridded/model-derived environmental data used by this project. The source endpoint, query parameters, retrieval date, locations, and scientific limitations are documented in [`data/raw/nasa_power/README.md`](data/raw/nasa_power/README.md) and [`docs/validacion_ubicaciones.md`](docs/validacion_ubicaciones.md). NASA POWER data are not local station measurements or measurements on Mars. Consult the [NASA POWER project](https://power.larc.nasa.gov/) for current data-use and citation guidance.

## Software and visual resources

- **Flutter and Material Design icons** are used for the Android application UI. The project uses Flutter's built-in Material icon set and does not bundle separately sourced photographs or fonts in `assets/`.
- Third-party package names and versions are recorded in [`pubspec.lock`](pubspec.lock) and [`mcp_server/uv.lock`](mcp_server/uv.lock). Their respective licenses and notices remain those of their authors and distributions.

## Project license decision

No project-level `LICENSE` has been selected in this repository snapshot. The project authors must choose and add one before redistribution; this notice does not grant a new license to the MarsMatch source code.
