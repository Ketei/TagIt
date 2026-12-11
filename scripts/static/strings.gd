class_name Strings
extends Node


static func nocasecmp_equal(string_a: String, string_b: String) -> bool:
	return string_a.to_upper() == string_b.to_upper()


# Random string based on time. Less probability of collission
static func random_string64() -> String:
	var random_array: PackedByteArray = var_to_bytes(Time.get_unix_time_from_system())
	for _a in range(36): # Each 3 adds 4 more characters
		random_array.append(randi() & 0xFF)
	
	return Marshalls.raw_to_base64(random_array).replace("+", "-").replace("/", "_")


static func random_string(num_chars: int) -> String:
	var byte_array := PackedByteArray()
	
	for _a in range(num_chars):
		byte_array.append(randi() & 0xFF)
	
	return (Marshalls.raw_to_base64(byte_array)
		.replace("+", "-")
		.replace("/", "_")
		.replace("=", "")
		.substr(0, num_chars))


static func title_case(text: String) -> String:
	var titled_string: String = ""
	for idx in range(text.length()):
		if idx == 0 or text[idx - 1] == " ":
			titled_string += text[idx].capitalize()
		else:
			titled_string += text[idx].to_lower()
	return titled_string


static func capitalize(text: String) -> String:
	if text.is_empty():
		return text
	elif text.length() == 1:
		return text.to_upper()
	else:
		return text[0].to_upper() + text.right(-1).to_lower()


static func split_and_strip(what: String, delimeter: String, allow_empty: bool = false) -> Array[String]:
	var pieces: Array[String] = []
	for piece in what.split(delimeter, allow_empty):
		pieces.append(piece.strip_edges())
	return pieces


static func begins_with_nocasecmp(what: String, begins_with: String) -> bool:
	return what.to_upper().begins_with(begins_with.to_upper())


static func is_invalid_prefix_character(unicode: int) -> bool:
	# Mayus
	return Math.is_between(unicode, 65, 90) or\
			# Minus
			Math.is_between(unicode, 97, 122) or\
			# Numbers
			Math.is_between(unicode, 48, 57) or\
			# "_"
			unicode == 95


static func split_tags(text: String, whitespace: String, separator: String) -> PackedStringArray:
	var packed := PackedStringArray()
	for tag in split_and_strip(text, separator):
		packed.append(tag.replace(whitespace, " "))
	return packed


static func split_overlapping(text: String, chunk_size: int) -> Array[String]:
	var result: Array[String] = []
	var start: int = 0
	
	while start <= text.length() - chunk_size:
		result.append(text.substr(start, chunk_size))
		start += 1
	
	return result


static func beautify_int(value: int) -> String:
	var formatted_number: String = str(value) # Convert the number to a string
	var count: int = 0
	var result: String = ""

	for char_idx in range(len(formatted_number) - 1, -1, -1): # Iterate backwards through the string
		result = formatted_number[char_idx] + result
		count += 1
		if count % 3 == 0 and char_idx != 0:
			result = "," + result # Add a comma every three digits

	return result


static func clean_prefix(from: String, prefix: String) -> String:
	while from.begins_with(prefix):
		from = from.trim_prefix(from)
	return from


static func clean_suffix(from: String, suffix: String) -> String:
	while from.ends_with(suffix):
		from = from.trim_suffix(suffix)
	return from


static func levenshtein_distance(string_1: String, string_2: String) -> float:
	# Written by ChatGPT
	var len_1: int = string_1.length()
	var len_2: int = string_2.length()
	
	# Empty vs something = completely different
	if (len_1 == 0 and len_2 != 0) or (len_2 == 0 and len_1 != 0):
		return 0.0

	# Initialize a 2D array to store the distances
	var dp: Array[Array] = []
	for i in range(len_1 + 1):
		dp.append([])
		for j in range(len_2 + 1):
			dp[i].append(0)
	
	# Initialize the first row and column of the array
	for i in range(len_1 + 1):
		dp[i][0] = i
	for j in range(len_2 + 1):
		dp[0][j] = j
	
	# Calculate Levenshtein distance
	for i in range(1, len_1 + 1):
		for j in range(1, len_2 + 1):
			if string_1[i - 1] == string_2[j - 1]:
				dp[i][j] = dp[i - 1][j - 1]
			else:
				dp[i][j] = min(dp[i - 1][j] + 1, dp[i][j - 1] + 1, dp[i - 1][j - 1] + 1)
	
	# Calculate similarity (1 - normalized distance)
	var distance: int = dp[len_1][len_2]
	var max_len:int = maxi(len_1, len_2)
	var similarity: float = 1.0 - float(distance) / float(max_len)
	return similarity


## Quantifies the textual similarity between [param string_1] and
## [param string_2]. The closer the return is to [code]1.0[/code] the more similar
## they are. The closer it is to [code]0.0[/code] the more different they are.[br]
## This calculates the Levenshtein distance using an O(N) memory optimization.
static func levenshtein_similarity(string_1: String, string_2: String, min_threshold: float = 0.0) -> float:
	var len_1: int = string_1.length()
	var len_2: int = string_2.length()

	if len_1 == 0 and len_2 == 0:
		return 1.0
	if len_1 == 0 or len_2 == 0:
		return 0.0

	if len_1 < len_2:
		var temp_str: String = string_1
		string_1 = string_2
		string_2 = temp_str

		var temp_len: int = len_1
		len_1 = len_2
		len_2 = temp_len

	# Added: Early exit if length difference alone makes reaching min_threshold impossible
	if min_threshold > 0.0 and (float(len_2) / float(len_1)) < min_threshold:
		return 0.0

	# Changed: Use PackedInt32Array instead of generic Array[int] for faster indexed writes
	var v0: PackedInt32Array = PackedInt32Array()
	var v1: PackedInt32Array = PackedInt32Array()
	v0.resize(len_2 + 1)
	v1.resize(len_2 + 1)

	for j: int in range(len_2 + 1):
		v0[j] = j

	for i: int in range(len_1):
		v1[0] = i + 1
		var c1: String = string_1[i]
		for j: int in range(len_2):
			var cost: int = 0 if c1 == string_2[j] else 1
			v1[j + 1] = mini(v1[j] + 1, mini(v0[j + 1] + 1, v0[j] + cost))

		var temp: PackedInt32Array = v0
		v0 = v1
		v1 = temp

	var distance: int = v0[len_2]
	return 1.0 - (float(distance) / float(len_1))


static func is_alphanumerical(character: String) -> bool:
	if character.is_empty():
		return false
	var char_code: int = character.unicode_at(0)
	return Math.is_betweeni(char_code, 65, 90) or Math.is_betweeni(char_code, 97, 122) or Math.is_betweeni(char_code, 48, 57)


static func get_string_prefix(string: String) -> String:
	string = string.strip_edges()
	if string.is_empty() or is_alphanumerical(string[0]):
		return ""
	
	var end_index: int = 0
	for char_idx in range(1, string.length()):
		if not is_alphanumerical(string[char_idx]):
			end_index = char_idx
	
	return string.substr(0, end_index + 1)


static func unescape_whitespace(raw_text: String) -> String:
	var result_chars := PackedStringArray()
	var text_length: int = raw_text.length()
	var index: int = 0
	while index < text_length:
		var current_char: String = raw_text[index]
		if current_char == "\\" and index + 1 < text_length:
			var next_char: String = raw_text[index + 1]
			match next_char:
				"n":
					result_chars.append("\n")
					index += 2
					continue
				"t":
					result_chars.append("\t")
					index += 2
					continue
				"\\":
					result_chars.append("\\")
					index += 2
					continue
		result_chars.append(current_char)
		index += 1
	return "".join(result_chars)
