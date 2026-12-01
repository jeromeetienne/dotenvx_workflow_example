///////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////
//	Cli — encrypt or decrypt a message with a Caesar cipher
///////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////

const UPPERCASE_ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
const LOWERCASE_ALPHABET = UPPERCASE_ALPHABET.toLowerCase();
const ALPHABET_LENGTH = UPPERCASE_ALPHABET.length;

/** Reads the configured shift and applies a Caesar cipher to a message. */
class Cli {
	/**
	 * Print the transformed message, or report invalid input.
	 * @returns Nothing.
	 */
	static run(): void {
		const [operation, message, ...extraArguments] = process.argv.slice(2);
		if ((operation !== 'encrypt' && operation !== 'decrypt') || message === undefined || extraArguments.length > 0) {
			console.error('Usage: npm run cli -- <encrypt|decrypt> "your message"');
			process.exitCode = 1;
			return;
		}

		const configuredShift = process.env.CAESAR_SHIFT?.trim() ?? '';
		const shift = Number(configuredShift);
		if (/^\d+$/.test(configuredShift) === false || shift >= ALPHABET_LENGTH) {
			console.error('Set CAESAR_SHIFT in .env.dotenvx_private_clear to a whole number from 0 to 25.');
			console.error('Then run the dotenvx encryption script.');
			process.exitCode = 1;
			return;
		}

		const forwardShift = operation === 'encrypt' ? shift : ALPHABET_LENGTH - shift;
		console.log(Cli.shiftMessage(message, forwardShift));
	}

	/**
	 * Shift English letters while preserving case and other characters.
	 * @param message The text to transform.
	 * @param forwardShift The number of positions to move forward in the alphabet.
	 * @returns The transformed text.
	 */
	private static shiftMessage(message: string, forwardShift: number): string {
		let result = '';
		for (const character of message) {
			const alphabet = UPPERCASE_ALPHABET.includes(character) ? UPPERCASE_ALPHABET : LOWERCASE_ALPHABET;
			const position = alphabet.indexOf(character);
			result += position === -1 ? character : alphabet[(position + forwardShift) % ALPHABET_LENGTH];
		}
		return result;
	}
}

Cli.run();
