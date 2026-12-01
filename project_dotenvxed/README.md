# Caesar cipher with dotenvx

This project reads `CAESAR_SHIFT` through dotenvx. `CAESAR_SHIFT` is the number of letters to move forward to encrypt a message or backward to decrypt a message. The project uses Node.js 24.14.0 and the version of dotenvx recorded in the package lock file.

## Set up the example

Run these commands from `project_dotenvxed`.

1. Install dotenvx.

   ```sh
   npm install
   ```

2. If `.env.dotenvx_private_clear` is missing, copy the [example file](.env.dotenvx_private_clear.example) to create it.

   ```sh
   cp .env.dotenvx_private_clear.example .env.dotenvx_private_clear
   ```

   Open `.env.dotenvx_private_clear` and replace `XXX` with a whole number from 0 to 25. Set `CAESAR_SHIFT=5` to follow the examples below.

3. Generate the encrypted configuration.

   ```sh
   npm run dotenv:encrypt
   ```

   The command keeps the readable number in `.env.dotenvx_private_clear` and writes the encrypted number to `.env.dotenvx_public_encrypted`. On the first run, it creates `.env.dotenvx_keys` with the public encryption key and private decryption key. Git ignores all three files.

## Encrypt and decrypt a message

`npm run cli` starts the command. The first `--` tells npm to pass everything after it to the program. The program takes an operation and a message. Single quotes keep the message together when it contains spaces.

```sh
npm run cli -- encrypt 'Hello, World!'
npm run cli -- decrypt 'Mjqqt, Btwqi!'
```

The commands print `Mjqqt, Btwqi!` and `Hello, World!`, respectively. Dotenvx may also print a status line. If that line says `via .env.keys`, the command still uses the explicit path `.env.dotenvx_keys` from [package.json](package.json).

To try a different shift, edit `CAESAR_SHIFT` in `.env.dotenvx_private_clear` and run `npm run dotenv:encrypt` again. The command reuses the keys and replaces the encrypted file. When decrypting a message, use the same shift used to encrypt it.

## What the encryption script does

`npm run dotenv:encrypt` runs [`scripts/dotenv_encrypt.sh`](scripts/dotenv_encrypt.sh).

1. If `.env.dotenvx_keys` is missing, the script puts a made-up value in `.env.dotenvx_public_encrypted` and calls `dotenvx encrypt` to generate the key pair. The script copies the public key into `.env.dotenvx_keys` alongside the private key.
2. The script runs `dotenvx encrypt --stdout` on `.env.dotenvx_private_clear` with the public key. `--stdout` tells dotenvx to send the encrypted contents to the script while leaving the input file intact. The script writes the result to `.env.dotenvx_public_encrypted`, replacing the placeholder or previous encrypted contents.
3. Dotenvx derives key entry names from filenames. For the output file, the public key entry must be named `DOTENV_PUBLIC_KEY_DOTENVX_PUBLIC_ENCRYPTED`. The script changes the name on the public key line to match the output filename. The matching private key entry in `.env.dotenvx_keys` is `DOTENV_PRIVATE_KEY_DOTENVX_PUBLIC_ENCRYPTED`.

When you run `npm run cli`, dotenvx recovers the clear shift using the private key and passes the shift to [`src/cli.ts`](src/cli.ts). The shift on disk stays encrypted in `.env.dotenvx_public_encrypted`.
