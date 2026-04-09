
# Remove duplicate characters from string
def remove_duplicates(text):
    result = ""

    for ch in text:
        if ch not in result:
            result += ch

    return result


input_string = "programming"
output_string = remove_duplicates(input_string)

print("Original String:", input_string)
print("Uniqe String:", output_string)