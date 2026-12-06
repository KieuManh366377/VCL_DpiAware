
# VCL_DpiAware

**Delphi VCL DPI-aware reusable library**

A small reusable Delphi VCL library providing DPI-aware base classes for forms and frames.

## Scope

This repository contains only the DPI-related source units:

- `uDpiAwareForm.pas` — base class for DPI-aware VCL forms.
- `uDpiAwareFrame.pas` — base classes for DPI-aware VCL frames and scrollable frames.

Application logging is intentionally excluded. The library must not depend on an application-specific logger, log file, logging configuration, or logging lifecycle.

## Requirements

- Embarcadero RAD Studio 13.1
- Delphi Win64
- Windows 11 x64
- VCL applications

The source should remain compatible with the supported RAD Studio environment and should not introduce dependencies on MSVC, GCC, CMake, or third-party runtime packages.

## Installation

1. Clone or download this repository.
2. Keep the source files in a shared library directory, for example:

   `D:\DelphiLibraries\VCL_DpiAware`

3. Add that directory to the Delphi project's **Search Path**.
4. Add the required units to the project uses clauses.
5. Derive forms or frames from the appropriate library base class.

Do not copy and maintain separate modified copies of these units in individual projects. Keep one shared, version-controlled source.

## Design principles

- Preserve existing public class names, method names, parameters, and behavior unless a deliberate API change is documented.
- Keep form scaling and frame scaling behavior distinct where required by the VCL lifecycle.
- Do not interfere with the VCL `ScaleForPPI` behavior of forms.
- Preserve the frame-specific scaling strategy; do not change `ScaleForPPI` without testing frame creation, parent assignment, monitor changes, and runtime scaling.
- Keep helper methods for DPI-based sizing and text measurement compatible with existing callers.
- Do not add application logging to the DPI units.
- Avoid unnecessary dependencies and global state.
- Keep comments in source code in Vietnamese with UTF-8 encoding.

## Current validation status

The library has been reported to build successfully and work in the owner's RAD Studio 13.1 Win64 environment.

This is a user-tested status, not a claim of automated CI coverage or universal per-monitor DPI correctness. Test the library in the target application and on monitors with different scaling settings before adopting a new release.

## Recommended test matrix

- Windows display scaling: 100%, 125%, 150%, 175%, and 200%.
- Form created from DFM.
- Form and controls created at runtime.
- Frame created at runtime and attached to a parent.
- Frame hosted in different containers.
- Scrollable frame with Memo, ListView, and other controls that handle mouse wheel input.
- Moving a window between monitors with different DPI values.
- Repeated creation and destruction of forms and frames.
- Integration into EXE, DLL, and Add-in projects where applicable.

## Versioning

Use Git tags for stable releases, for example:

- `v1.0.0-rc1`
- `v1.0.0`

Do not change public APIs or scaling behavior in a patch release without documenting the compatibility impact.

## License

No license has been specified yet. Add a `LICENSE` file before redistributing this library or granting others explicit reuse rights.
