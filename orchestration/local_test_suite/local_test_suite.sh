#!/bin/bash

# Get the directory of this script
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

# Get the parent directory (orchestration)
ORCHESTRATION_DIR="$(dirname "$SCRIPT_DIR")"

# Function to print colored output
print_colored() {
    python3 -c "
import sys
from colorama import init, Fore, Back, Style
init()
color = sys.argv[1]
message = ' '.join(sys.argv[2:])
colors = {'RED': Fore.RED, 'GREEN': Fore.GREEN, 'YELLOW': Fore.YELLOW, 'BLUE': Fore.BLUE, 'MAGENTA': Fore.MAGENTA, 'CYAN': Fore.CYAN, 'WHITE': Fore.WHITE}
print(f'{colors[color]}{Style.BRIGHT}{message}{Style.RESET_ALL}')
    " "$@"
}

# Function to run SQLFluff on a file
run_sqlfluff() {
    local file="$1"
    local relative_path="${file#dbt/models/}"
    print_colored MAGENTA "Running SQLFluff on $file..."
    sqlfluff lint "dbt/models/$relative_path" --dialect snowflake --templater jinja
}

# Print header
print_colored CYAN "============================================================"
print_colored CYAN "                      Changed Files                         "
print_colored CYAN "============================================================"

# Get the changed files, including uncommitted changes
changed_files=$(git diff --name-only master && git ls-files --others --exclude-standard)

# Print changed files
echo "$changed_files" | while IFS= read -r file; do
    if [[ -n "$file" ]]; then
        print_colored GREEN "  • $file"
    fi
done

# Print total number of changed files
total_files=$(echo "$changed_files" | wc -l)
print_colored YELLOW ""
print_colored YELLOW "Total number of changed files: $total_files"

# Run SQLFluff on changed SQL files in data/dbt/models/
print_colored MAGENTA ""
print_colored MAGENTA "Running SQLFluff on changed SQL files in dbt/models/ and subdirectories..."
echo "$changed_files" | while IFS= read -r file; do
    if [[ "$file" == dbt/models/*.sql || "$file" == dbt/models/**/*.sql ]]; then
        run_sqlfluff "$file"
    fi
done

# Python Linting
print_colored MAGENTA ""
print_colored MAGENTA "Running Python Linting..."
python_files=()
print_colored BLUE "Changed Python (.py) Files: "
while IFS= read -r file; do
    if [[ "$file" == *.py ]]; then
        print_colored GREEN "  • $file"
        python_files+=("$file")
    fi
done <<< "$changed_files"

print_colored YELLOW "Found ${#python_files[@]} Python files to lint."

if [ ${#python_files[@]} -gt 0 ]; then
    # Check if requirements are already installed
    print_colored MAGENTA "Checking requirements for Python Lint"
    if ! pip3 freeze | grep -q -f "$ORCHESTRATION_DIR/python_lint/requirements.txt"; then
        print_colored MAGENTA "Installing linting requirements..."
        pip3 -q install -r "$ORCHESTRATION_DIR/python_lint/requirements.txt"
    else
        print_colored GREEN "Linting requirements already installed."
    fi
    print_colored MAGENTA "Running Flake8..."
    if flake8 --config="$ORCHESTRATION_DIR/python_lint/.flake8" "${python_files[@]}"; then
        print_colored GREEN "Congratulations! No Python lint issues were found."
    else
        print_colored RED "Lint issues were found. Please fix them and try again."
    fi
fi

# Array of test scripts (using relative paths from the orchestration directory)
test_scripts=(
    "dbt_test/dbt_docs_test.py"
    "dbt_test/dbt_dir_test.py"
    "dbt_test/dbt_mandatory_tests_check.py"
    "dbt_test/dbt_schema_test.py"
    # Add more test scripts here
)

# Run each test script
for script in "${test_scripts[@]}"; do
    full_path="$ORCHESTRATION_DIR/$script"
    if [ -f "$full_path" ]; then
        print_colored MAGENTA ""
        print_colored MAGENTA "Running $script..."
        CHANGED_FILES="$changed_files" python3 "$full_path"
    else
        print_colored RED ""
        print_colored RED "Warning: $script not found at $full_path. Skipping."
    fi
done

# Print footer
print_colored CYAN ""
print_colored CYAN "============================================================"
print_colored CYAN "                   Tests Completed                          "
print_colored CYAN "============================================================"
