# Composer template for A12S Factory projects

This project template should provide a kickstart for managing your site
dependencies with [Composer](https://getcomposer.org/).

## Requirement
- composer

## Usage

```bash
composer create-project aion-solutions/a12sfactory-project MY_PROJECT --stability dev --no-interaction
```

The `composer create-project` command passes ownership of all files to the
project that is created. You should create a new git repository, and commit
all files not excluded by the `.gitignore` file.

Copy the `.env.example` to `.env` and eventually edit it to adapt the
environment variables.

## Test the project locally

This relies on the `packages-local.json` file, which tells Composer to use the
local package. Based on the following tree, where the `package` folder contains
the local projects and the `sources` folder is the installation folder:

```bash
├── packages
│   ├── a12sfactory
│   └── a12sfactory-project
└── sources
```

The command below creates a new project, assumed it is executed at the same
level as the `packages` and `sources` folders.

The command below installs the project by copying it instead of creating a symlink.

```bash
(export COMPOSER_MIRROR_PATH_REPOS=1 && composer create-project --repository=./packages/a12sfactory-project/packages-local.json aion-solutions/a12sfactory-project sources --stability dev --no-interaction)
```

The command below does the same without installing the dependencies.

```
(export COMPOSER_MIRROR_PATH_REPOS=1 && composer create-project --repository=./packages/a12sfactory-project/packages-local.json aion-solutions/a12sfactory-project sources --stability dev --no-interaction --no-install)
```

## Use local version of composer packages

The local packages should be installed in the `packages` folder. 

Update the installed composer.json file to use the local packages, by adding the
following lines at the beginning of the `repositories` section:

```json
    "repositories": {
        "aion-solutions": {
            "type": "path",
            "url": "../packages/*",
            "symlink": true
        },
        ...
```
