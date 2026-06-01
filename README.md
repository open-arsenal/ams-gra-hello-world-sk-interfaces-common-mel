# MEL (MFA Encapsulation Layer)

Base definitions and common abstractions for the Multi-Function Aperture (MFA) Encapsulation Layer.

This package provides pure virtual interfaces, fundamental types, errors, buffers, and commands that are inherited by both IR (Electro-Optical/Infrared) and RF (Radio Frequency) sensor capabilities.

## Features
- Pure virtual interfaces
- Fundamental types and errors
- Databuffers
- Core commands

## Build

You can validate the headers and build the project structure locally:

```bash
make check
```

The container build validates the environment parity:

```bash
docker build -t common-mel-test -f Containerfile .
```

## License

This project is licensed under the Apache License 2.0 - see the [LICENSE](LICENSE) and [INTENT.md](INTENT.md) files for details.

