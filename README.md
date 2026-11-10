# MEL (MFA Encapsulation Layer)

Base definitions and common abstractions for the Multi-Function Aperture (MFA) Encapsulation Layer.

This package provides pure virtual interfaces, fundamental types, errors, buffers, and commands that are inherited by both IR (Electro-Optical/Infrared) and RF (Radio Frequency) sensor capabilities.

## Features
- Pure virtual interfaces
- Fundamental types and errors
- Databuffers
- Core commands

## Build and validation

Validate headers, build tests, run lint checks, and verify repository documentation locally:

```bash
make gate
```

You can also run incremental checks:

```bash
make check
make audit
```

The multi-stage container build validates environment parity and packages the runtime image:

```bash
podman build -t common-mel -f Containerfile .
```

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for the local verification workflow, code style guidelines, and merge request requirements.

## License

This project is licensed under the Apache License 2.0 - see the [LICENSE](LICENSE) and [INTENT.md](INTENT.md) files for details.

