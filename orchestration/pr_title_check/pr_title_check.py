import re
import sys
import os
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr


def validate_pr_title(title):
    """
    Validates the format of a given pull request (PR) title according to predefined rules.

    This function checks the following aspects of the PR title:
    1. **Format**: The title must match a specific regex pattern that ensures it starts with a lowercase
    prefix followed by a colon, includes a space, a ticket number, and a description.
    2. **Prefix**: The title must start with one of the allowed prefixes (e.g., 'feat:', 'fix:', etc.).
    3. **Length**: The length of the title must be greater than the `min_length` characters.

    Parameters:
    - title (str): The PR title to be validated.

    Returns:
    - tuple: A tuple containing two elements:
        - A boolean indicating if the title is valid (`True`) or invalid (`False`).
        - A string providing details about the validation result:
            - If invalid, the string will include a list of errors and a summary of the rules.
            - If valid, the string will simply state "PR title is valid".
    """
    regex = r'^[a-z]+:\s[A-Z]+-\d+\s\w*'
    allowed_prefixes = ['feat:', 'fix:', 'refactor:', 'docs:', 'style:', 'test:', 'chore:']
    not_allowed_characters = ["(", ")", "#", "\"", "'"]
    min_length = 17
    is_revert = title.startswith("Revert")
    error_message = ""

    errors = []

    if is_revert:
        return error_message

    # Check regex format
    if not re.match(regex, title):
        errors.append(
            "Title must start with a lowercase prefix followed by a colon (e.g., 'fix:')"
            " and follow the pattern 'prefix: TICKET-123 description'"
        )

    # Check allowed prefixes
    if not any(title.startswith(prefix) for prefix in allowed_prefixes):
        errors.append(f"PR title must start with one of the allowed prefixes: {', '.join(allowed_prefixes)}")

    # Check length
    if len(title) < min_length:
        errors.append(f"PR title length is invalid. Length must be greater than {min_length} characters.")

    # Check not allowed not_allowed_characters
    if any(character in title for character in not_allowed_characters):
        errors.append(
            'PR title is invalid. The PR title can not contain the'
            f'following characters {not_allowed_characters}'
        )

    if errors:
        rules = [
            f"Title must start with a lowercase prefix followed by a colon ({allowed_prefixes})",
            "A space must separate the prefix from the next part of the title",
            "The next part must start with uppercase letters, followed by a hyphen and digits (e.g., 'DP-123')",
            "There should be a space after the ticket number, followed by a description",
            f"Titles must be greater than {min_length} characters.",
            f"Title must not contain reserved characters ({not_allowed_characters})"
        ]
        rules_message = "\n".join(f"- {rule}" for rule in rules)
        error_message += (
            f"\n\nPR title '{title}' does not match the required format:\n\n"
            f"Errors:\n" + "\n".join(f"- {error}" for error in errors) + "\n\n"
            f"Please ensure your title follows these rules:\n{rules_message}\n"
        )

    return error_message


if __name__ == "__main__":
    pr_title = os.environ.get("GITHUB_PR_TITLE")
    if not pr_title:
        log.error("No PR title found.")
        sys.exit(1)
    message = validate_pr_title(pr_title)
    if message:
        log.error(message)
        comment_on_pr(comment_body=message)
        sys.exit(1)
    else:
        log.info("PR title is valid.")
