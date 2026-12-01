# Caesar cipher with a plain configuration file

This command reads `CAESAR_SHIFT` from `.env`. `CAESAR_SHIFT` is the number of letters to move forward when encrypting and backward when decrypting. The shift wraps around the alphabet. A forward shift of one changes `Z` to `A`. The command preserves uppercase and lowercase letters, spaces, and punctuation.

## Set up the example

Use Node.js 24.14.0, the version used to test this example. The project uses Node.js built-in features and has no dependencies to install.

The checked-in [.env](.env) contains `CAESAR_SHIFT=5`. Open the file to see the setting the program will read. Edit the number to try any whole number from 0 to 25. The [.env.example](.env.example) template explains the range if you want to make a new configuration file.

The shift is public sample data. A Caesar cipher is a learning example and should never protect real secrets.

## Encrypt and decrypt a message

`npm run cli` starts the command. The first `--` tells npm to pass everything after it to the program. The program takes an operation and a message. Quotes keep the message together when it contains spaces.

```sh
npm run cli -- encrypt 'Hello, World!'
```

The command prints `Mjqqt, Btwqi!`. Use the same shift to recover the original message:

```sh
npm run cli -- decrypt 'Mjqqt, Btwqi!'
```

The command prints `Hello, World!`.
