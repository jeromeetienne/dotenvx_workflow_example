# Dotenvx workflow example

Start with the [clean dotenvx workflow](CLEAN_DOTENVX_WORKFLOW.md) if you want to use dotenvx in your own project. The guide defines the files, explains which ones belong in Git, and shows how to run the [shared Bash encryption script](scripts/dotenv_encrypt.sh) directly.

## Run the Caesar cipher examples

The two examples use `CAESAR_SHIFT`, the number of letters to move forward when encrypting and backward when decrypting. Both ship with the sample shift `5`. Use Node.js 24.14.0, the version used to test the examples.

From the repository root, run the [example without dotenvx](examples/without_dotenvx/README.md):

```sh
cd examples/without_dotenvx
npm run cli -- encrypt 'Hello, World!'
```

Then run the [example with dotenvx](examples/with_dotenvx/README.md):

```sh
cd ../with_dotenvx
npm install
npm run cli -- encrypt 'Hello, World!'
npm run cli -- decrypt 'Mjqqt, Btwqi!'
```

Both encryption commands print `Mjqqt, Btwqi!`. The decryption command prints `Hello, World!`.

## See the configuration and demo keys

| File | What it contains |
| --- | --- |
| [Plain configuration](examples/without_dotenvx/.env) | The readable shift. Node.js loads the shift directly. |
| [Readable dotenvx configuration](examples/with_dotenvx/.env.dotenvx_private_clear) | The readable shift you edit before running the encryption script. |
| [Encrypted dotenvx configuration](examples/with_dotenvx/.env.dotenvx_public_encrypted) | The encrypted shift and the public encryption key. |
| [Demo key file](examples/with_dotenvx/.env.dotenvx_keys) | The public encryption key and the matching private decryption key. Both keys are published so you can inspect and run the complete example. |

**The demo private key is public.** Use this key pair only with public sample data. When you want to change the example shift, edit the readable configuration and run `bash ../../scripts/dotenv_encrypt.sh` from `examples/with_dotenvx`.

## Why this repository exists

The dotenvx quickstart shows how to encrypt one `.env` file in place. Keeping a readable input file and a separate encrypted output raises practical questions about which files are read and written, where the private key lives, and why the encrypted filename changes the names dotenvx looks for. This repository documents that workflow and shows it in a runnable example. [Dotenvx quickstart](https://dotenvx.com/docs/quickstart/)
