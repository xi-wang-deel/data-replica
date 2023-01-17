import os
import re
import sys

PR_MESSAGE = os.getenv("DRONE_COMMIT_MESSAGE")
DESCRIPTION_SECTION_PATTERN = (
    r"(?<=#### Summary and Business Context\r\n)[\W\w\n]+(?=\* Jira)"
)
LIST_OF_CHANGES_PATTERN = (
    r"(?<=## Changes\r\n#### List of changes\r\n)[\W\w\n]+(?=## Future)"
)


def get_section_text(pattern: str) -> str:
    """gets the text in the PR description"""
    try:
        section_text = re.search(pattern, PR_MESSAGE).group()
        print(section_text)
        return section_text
    except AttributeError:
        print(f"Regex pattern: {pattern}")
        print(PR_MESSAGE)
        print(
            "AttributeError: This error usually happens when the PR template structure was changed.\n"
            "Make sure that the PR structure remains untouched and you've filled in the Description and List"
            "of changes sections."
        )
        sys.exit(1)


def check_section_validity(section_text: str) -> bool:
    # checks if there is a word with length >= 3
    pattern = r"\w{3,}"

    if re.search(pattern, section_text) is None:
        return False
    else:
        return True


def template_check():
    """checks if the PR is using the template"""
    if PR_MESSAGE in [None, ""]:
        print("The PR template is empty! Are you sure you are using the template?")
        return sys.exit(1)

    description_text = get_section_text(DESCRIPTION_SECTION_PATTERN)
    valid_description = check_section_validity(description_text)

    list_of_changes_text = get_section_text(LIST_OF_CHANGES_PATTERN)
    valid_list_of_changes = check_section_validity(list_of_changes_text)

    if not valid_description:
        print(
            "The description is not filled in correctly. Please add a description with at least 3 characters."
        )
    if not valid_list_of_changes:
        print(
            "The list the changes is not filled in correctly. Please describe your changes with at least 3 characters"
        )

    if not valid_description or not valid_list_of_changes:
        return sys.exit(1)  # triggers a drone step failure


if __name__ == "__main__":
    template_check()
