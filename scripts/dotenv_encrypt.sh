#!/usr/bin/env bash
# Run from the project directory containing .env.dotenvx_private_clear.
# Read that file and generate .env.dotenvx_public_encrypted beside it.

# Stop on a failed command (-e) or an unset variable (-u). With pipefail,
# the encryption pipeline fails if dotenvx fails, even if sed succeeds.
set -euo pipefail

# Give the current user access to newly created files.
# Deny access to other users, including for the new private key file.
umask 077

# DOTENVX_PRIVATE_CLEAR_FILENAME is the file you edit. It holds the readable settings.
DOTENVX_PRIVATE_CLEAR_FILENAME='.env.dotenvx_private_clear'
# DOTENVX_PUBLIC_ENCRYPTED_FILENAME is the file dotenvx reads when starting the program.
DOTENVX_PUBLIC_ENCRYPTED_FILENAME='.env.dotenvx_public_encrypted'
# DOTENVX_KEYS_FILENAME holds the public encryption key and private decryption key.
DOTENVX_KEYS_FILENAME='.env.dotenvx_keys'
# PUBLIC_KEY_VARNAME is the text before the equals sign on the public key
# line for .env.dotenvx_public_encrypted.
PUBLIC_KEY_VARNAME='DOTENV_PUBLIC_KEY_DOTENVX_PUBLIC_ENCRYPTED'
# DOTENVX_EXE_PATH points to the copy of dotenvx installed by npm install.
DOTENVX_EXE_PATH='./node_modules/.bin/dotenvx'
# LOCAL_OPTIONS keeps key handling local by disabling Armor, the operating
# system key store, 1Password, and Bitwarden.
LOCAL_OPTIONS=(--no-armor --no-native --no-1password --no-bitwarden)

# Check that the local dotenvx executable is available before writing files.
if [[ ! -x "$DOTENVX_EXE_PATH" ]]; then
	printf 'Dotenvx is missing. Run npm install in this project folder to install dotenvx.\n' >&2
	exit 1
fi

# The clear file supplies the settings dotenvx will encrypt.
if [[ ! -f "$DOTENVX_PRIVATE_CLEAR_FILENAME" ]]; then
	printf 'Create %s with your readable settings first.\n' "$DOTENVX_PRIVATE_CLEAR_FILENAME" >&2
	exit 1
fi

# Reuse the keys beside package.json when the key file exists.
if [[ ! -f "$DOTENVX_KEYS_FILENAME" ]]; then
	# --stdout does not save a new private key. To generate a key pair, run
	# dotenvx on the made-up setting KEY_SETUP=placeholder. Write the
	# placeholder to DOTENVX_PUBLIC_ENCRYPTED_FILENAME so dotenvx derives the key names
	# from that filename. The readable settings stays in DOTENVX_PRIVATE_CLEAR_FILENAME.
	printf 'KEY_SETUP=placeholder\n' > "$DOTENVX_PUBLIC_ENCRYPTED_FILENAME"
	"$DOTENVX_EXE_PATH" encrypt --file "$DOTENVX_PUBLIC_ENCRYPTED_FILENAME" --env-keys-file "$DOTENVX_KEYS_FILENAME" "${LOCAL_OPTIONS[@]}" >/dev/null

	# Dotenvx put the public key in DOTENVX_PUBLIC_ENCRYPTED_FILENAME and the private key
	# in DOTENVX_KEYS_FILENAME. Append the public key line so DOTENVX_KEYS_FILENAME holds both.
	sed -n "/^${PUBLIC_KEY_VARNAME}=/p" "$DOTENVX_PUBLIC_ENCRYPTED_FILENAME" >> "$DOTENVX_KEYS_FILENAME"
fi

# PUBLIC_KEY holds the characters between the quotes on the public key line.
# sed ignores any comment dotenvx wrote after the closing quote.
PUBLIC_KEY=$(sed -nE "s/^${PUBLIC_KEY_VARNAME}=\"([^\"]+)\"([[:blank:]]*#.*)?[[:blank:]]*$/\1/p" "$DOTENVX_KEYS_FILENAME")
if [[ -z "$PUBLIC_KEY" ]]; then
	printf 'The public encryption key is missing from %s.\n' "$DOTENVX_KEYS_FILENAME" >&2
	exit 1
fi

# --file tells dotenvx where to read the readable settings. --with supplies
# the existing public key. --stdout sends the encrypted file contents through
# the pipe to sed and leaves DOTENVX_PRIVATE_CLEAR_FILENAME untouched.
#
# Dotenvx names the public key line after .env.dotenvx_private_clear.
# sed changes only the name before the equals sign to match
# .env.dotenvx_public_encrypted. The > replaces that file directly.
"$DOTENVX_EXE_PATH" encrypt --stdout --file "$DOTENVX_PRIVATE_CLEAR_FILENAME" --with "$PUBLIC_KEY" "${LOCAL_OPTIONS[@]}" |
	sed "s/^DOTENV_PUBLIC_KEY_DOTENVX_PRIVATE_CLEAR=/${PUBLIC_KEY_VARNAME}=/" > "$DOTENVX_PUBLIC_ENCRYPTED_FILENAME"

# Confirm dotenvx produced the public key line expected by the output filename.
# grep -q checks without printing the line.
if ! grep -q "^${PUBLIC_KEY_VARNAME}=" "$DOTENVX_PUBLIC_ENCRYPTED_FILENAME"; then
	printf 'Dotenvx did not produce the expected public key line.\n' >&2
	exit 1
fi

printf 'Encrypted %s into %s using %s.\n' "$DOTENVX_PRIVATE_CLEAR_FILENAME" "$DOTENVX_PUBLIC_ENCRYPTED_FILENAME" "$DOTENVX_KEYS_FILENAME"
