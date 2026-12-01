# Clean dotenvx workflow

This guide sets up dotenvx in your own project directory. You edit the readable configuration, generate a separate encrypted file for Git, and keep the private key outside Git.

## Files and Git rules

| File | What it contains | Track in Git? |
| --- | --- | --- |
| `.env.dotenvx_private_clear` | Readable settings in `NAME=value` form. Edit this file when settings change. | **Must not track.** |
| `.env.dotenvx_public_encrypted` | Encrypted settings and the public key used to encrypt them. | **Must track.** Check that every secret is encrypted before adding the file. |
| `.env.dotenvx_keys` | The private key used to decrypt the settings, plus a copy of the public key. | **Must not track.** |
| `.gitignore` | The rules that keep the readable configuration and key file out of Git. | **Must track.** |
| `scripts/dotenv_encrypt.sh` | The Bash script that generates the encrypted configuration. | **Track the script** if you copy it into your project. |

## 1. Put the script in your project and install dotenvx

Copy [dotenv_encrypt.sh](scripts/dotenv_encrypt.sh) into the `scripts/` folder of your project. From your project directory, install the version used by this workflow:

```sh
npm install --save-exact @dotenvx/dotenvx@2.38.2
```

The script uses the dotenvx executable installed at `./node_modules/.bin/dotenvx`. Run the remaining commands from your project directory, where the configuration files will live.

## 2. Add the two Git ignore rules

Add these lines to `.gitignore` at the root of your project. Keep any existing rules.

```gitignore
/.env.dotenvx_private_clear
/.env.dotenvx_keys
```

## 3. Write a setting and encrypt it

Create `.env.dotenvx_private_clear` with this line:

```dotenv
EXAMPLE_TEXT=blue-bicycle
```

`EXAMPLE_TEXT` is the name of a sample setting. The readable value is `blue-bicycle`. Run the Bash script directly:

```sh
bash scripts/dotenv_encrypt.sh
```

On the first run, the script creates `.env.dotenvx_keys` with a new key pair. The script reads `.env.dotenvx_private_clear` and writes the encrypted result to `.env.dotenvx_public_encrypted`. The readable file stays intact. To change a setting, edit the readable file and rerun the script. The script reuses the saved keys.

## 4. Try loading the encrypted setting

```sh
./node_modules/.bin/dotenvx run --file .env.dotenvx_public_encrypted \
  --env-keys-file .env.dotenvx_keys --strict -- \
  node -e 'console.log(process.env.EXAMPLE_TEXT)'
```

`--file` selects the encrypted configuration. `--env-keys-file` selects the file with the private key. `--strict` stops the command if dotenvx reports an error. After `--` comes the program to run. The Node.js command prints `blue-bicycle`. Use your own application command after `--` when you apply the workflow to your project.

## 5. Check what Git will track

```sh
git add -- .gitignore scripts/dotenv_encrypt.sh .env.dotenvx_public_encrypted
git ls-files -- .env.dotenvx_private_clear .env.dotenvx_keys .env.dotenvx_public_encrypted
```

The last command should print only `.env.dotenvx_public_encrypted`. Git ignore rules apply to untracked files. If Git already tracks one of the private files, remove it from the index. If a real secret or private key was committed, rotate it because older commits can still contain it.
