# Dotenvx workflow example

Two standalone projects run the same Caesar cipher. Both use a setting called `CAESAR_SHIFT`, the number of letters to move forward when encrypting and backward when decrypting. With `CAESAR_SHIFT=5`, the command encrypts `Hello, World!` as `Mjqqt, Btwqi!`. Both projects use a number you can share and require no account or personal credential.

| Project | Where the command gets the shift |
| --- | --- |
| [project_plain](project_plain/README.md) | Node.js reads the number from a plain `.env` file. |
| [project_dotenvxed](project_dotenvxed/README.md) | Dotenvx decrypts the number from `.env.dotenvx_public_encrypted` using the private key in `.env.dotenvx_keys`. |

Use Node.js 24.14.0, the version used to test both projects. Start with [the plain project](project_plain/README.md), then follow [the dotenvx project](project_dotenvxed/README.md). Each project explains which files to create, which commands to run, and what the commands should print.

## Why this example exists

The dotenvx quickstart shows how to encrypt one `.env` file in place. We wanted to keep the readable configuration available for editing and generate a separate encrypted file for the application. That workflow raised practical questions. How do you keep the readable input intact? Where does the private key go? Why does the name of the encrypted file matter when dotenvx looks for the key? [Dotenvx quickstart](https://dotenvx.com/docs/quickstart/)

The dotenvx project uses three files so you can see exactly what each file contains.

| File in `project_dotenvxed` | What it holds |
| --- | --- |
| `.env.dotenvx_private_clear` | The readable shift. Edit this file when you change the shift. |
| `.env.dotenvx_public_encrypted` | The encrypted shift and the public key used to encrypt the shift. |
| `.env.dotenvx_keys` | The private key used to decrypt the shift, plus a copy of the public key. |

`npm run dotenv:encrypt` reads the clear file and generates the encrypted file. `npm run cli` reads the encrypted file and the key file through dotenvx. Dotenvx passes the readable shift to the running Caesar cipher command.

The Caesar cipher is a learning example. Dotenvx encrypts the configuration file independently of the Caesar cipher.
