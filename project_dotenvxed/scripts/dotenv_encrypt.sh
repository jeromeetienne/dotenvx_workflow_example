#!/usr/bin/env bash
# Read the Caesar shift from .env.dotenvx_private_clear and generate
# .env.dotenvx_public_encrypted for the Caesar cipher command to use.

# Stop on a failed command (-e) or an unset variable (-u). With pipefail,
# the encryption pipeline fails if dotenvx fails, even if sed succeeds.
set -euo pipefail

# BASH_SOURCE[0] is the path to this script. Move one level up from scripts/
# so every relative filename below is relative to the project folder.
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Give the current user access to newly created files.
# Deny access to other users, including for the new private key file.
umask 077

# DOTENVX_PRIVATE_CLEAR_FILENAME is the file you edit. It holds the readable shift.
DOTENVX_PRIVATE_CLEAR_FILENAME='.env.dotenvx_private_clear'
# DOTENVX_PUBLIC_ENCRYPTED_FILENAME is the file the Caesar cipher command reads through dotenvx.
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

# The clear file supplies CAESAR_SHIFT, the number of letters to move when encrypting.
if [[ ! -f "$DOTENVX_PRIVATE_CLEAR_FILENAME" ]]; then
	printf 'Create %s with your readable Caesar shift first.\n' "$DOTENVX_PRIVATE_CLEAR_FILENAME" >&2
	exit 1
fi

# Reuse the keys beside package.json when the key file exists.
if [[ ! -f "$DOTENVX_KEYS_FILENAME" ]]; then
	# --stdout does not save a new private key. To generate a key pair, run
	# dotenvx on the made-up setting KEY_SETUP=placeholder. Write the
	# placeholder to DOTENVX_PUBLIC_ENCRYPTED_FILENAME so dotenvx derives the key names
	# from that filename. The readable shift stays in DOTENVX_PRIVATE_CLEAR_FILENAME.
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

# Check that the generated CAESAR_SHIFT value begins with encrypted:.
# grep -q checks without printing the line.
if ! grep -q '^CAESAR_SHIFT="\{0,1\}encrypted:' "$DOTENVX_PUBLIC_ENCRYPTED_FILENAME"; then
	printf 'Dotenvx did not produce an encrypted CAESAR_SHIFT setting.\n' >&2
	exit 1
fi

printf 'Encrypted %s into %s using %s.\n' "$DOTENVX_PRIVATE_CLEAR_FILENAME" "$DOTENVX_PUBLIC_ENCRYPTED_FILENAME" "$DOTENVX_KEYS_FILENAME"
