# Dotenvx workflow example

Two standalone projects run the same Caesar cipher. Both use `CAESAR_SHIFT`, the number of letters to move forward when encrypting and backward when decrypting. Both ship with the sample shift `5`, which turns `Hello, World!` into `Mjqqt, Btwqi!`.

## Run both projects

Use Node.js 24.14.0, the version used to test both projects. From the repository root, run the plain example:

```sh
cd project_plain
npm run cli -- encrypt 'Hello, World!'
```

Then run the dotenvx example:

```sh
cd ../project_dotenvxed
npm install
npm run cli -- encrypt 'Hello, World!'
npm run cli -- decrypt 'Mjqqt, Btwqi!'
```

Both encryption commands print `Mjqqt, Btwqi!`. The decryption command prints `Hello, World!`. The configuration files and demo keys are already present in Git, so the first run needs no key setup.

## Where the files and keys are

| File | What it contains |
| --- | --- |
| [Plain configuration](project_plain/.env) | `project_plain/.env` holds the readable shift. Node.js loads the shift directly. |
| [Readable dotenvx configuration](project_dotenvxed/.env.dotenvx_private_clear) | `project_dotenvxed/.env.dotenvx_private_clear` holds the readable shift you edit before running the encryption script. |
| [Encrypted dotenvx configuration](project_dotenvxed/.env.dotenvx_public_encrypted) | `project_dotenvxed/.env.dotenvx_public_encrypted` holds the encrypted shift and the public encryption key. |
| [Demo key file](project_dotenvxed/.env.dotenvx_keys) | `project_dotenvxed/.env.dotenvx_keys` holds the public encryption key and the matching private decryption key. Both demo keys are published so you can read the complete example and run it immediately. |

**The demo private key is public.** Use this key pair only with public sample data. For private credentials, generate a different key pair and keep the readable configuration and private key out of Git.

## Change the shift and regenerate the encrypted file

In `project_plain`, edit `CAESAR_SHIFT` in [.env](project_plain/.env) and run the command again.

In `project_dotenvxed`, edit `CAESAR_SHIFT` in [.env.dotenvx_private_clear](project_dotenvxed/.env.dotenvx_private_clear) and run `npm run dotenv:encrypt`. This command runs [scripts/dotenv_encrypt.sh](project_dotenvxed/scripts/dotenv_encrypt.sh). The script reads the clear configuration, uses the public key to encrypt the shift, and writes the result to [.env.dotenvx_public_encrypted](project_dotenvxed/.env.dotenvx_public_encrypted). The clear file stays readable. When you run `npm run cli`, dotenvx reads the encrypted file, decrypts the shift with the private key, and passes the readable shift to the running Caesar cipher command.

See [the plain project](project_plain/README.md) and [the dotenvx project](project_dotenvxed/README.md) for the full setup and the exact encryption steps.

## Why this example exists

The dotenvx quickstart shows how to encrypt one `.env` file in place. Keeping a readable input file and a separate encrypted output adds questions about which files are read and written, where the private key lives, and why the encrypted filename changes the names dotenvx looks for. This repository lays out the complete workflow with files you can inspect. [Dotenvx quickstart](https://dotenvx.com/docs/quickstart/)

The Caesar cipher transforms the sample message. Dotenvx encrypts the configuration independently of the Caesar cipher.
