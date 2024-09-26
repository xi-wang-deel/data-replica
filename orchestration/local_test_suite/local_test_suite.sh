#!/bin/bash

# Get the directory of this script
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

# Get the parent directory (orchestration)
ORCHESTRATION_DIR="$(dirname "$SCRIPT_DIR")"

# Initialize counters
total_tests=0
passed_tests=0

# Initialize an array to store names of failed tests
failed_tests=()

# Flag to run dbt parse
run_dbt_parse=false
# Flag to run SQLFluff fix
run_sqlfluff_fix=false
dbt_dir=""

# Parse command line options
while [[ $# -gt 0 ]]; do
  case $1 in
    -p|--parse)
      run_dbt_parse=true
      shift
      ;;
    -f|--fix)
      run_sqlfluff_fix=true
      shift
      ;;
    --dbt-dir)
      dbt_dir="$2"
      shift 2
      ;;
    -i|--impact)
      run_impact_analysis=true
      shift
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
done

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

# Function to run dbt parse
run_dbt_parse() {
    if [ -z "$dbt_dir" ]; then
        print_colored RED "Error: dbt directory not specified. Use --dbt-dir to specify the directory."
        exit 1
    fi

    print_colored MAGENTA "Running dbt parse in $dbt_dir..."

    # Save current directory
    current_dir=$(pwd)

    # Change to dbt directory
    cd "$dbt_dir" || exit 1

    if dbt parse; then
        print_colored GREEN "dbt parse completed successfully."
    else
        print_colored RED "dbt parse failed. Exiting script."
        # Change back to original directory before exiting
        cd "$current_dir" || exit 1
        exit 1
    fi

    # Change back to original directory
    cd "$current_dir" || exit 1
}

# Run dbt parse if flag is set
if $run_dbt_parse; then
    run_dbt_parse
fi


# Function to run SQLFluff on a file
run_sqlfluff() {
    local file="$1"
    local relative_path="${file#dbt/models/}"
    print_colored MAGENTA "Running SQLFluff on $file..."
    output=$(sqlfluff lint "dbt/models/$relative_path" --dialect snowflake --templater jinja)
    if echo "$output" | grep -qE "== \[$file\] FAIL[[:space:]]*$"; then
        echo "$output"
        return 1
    else
        print_colored GREEN "SQLFluff test PASSED for $file"
        return 0
    fi
}

# Function to run SQLFluff fix on a file
run_sqlfluff_fix() {
    local file="$1"
    local relative_path="${file#dbt/models/}"
    print_colored MAGENTA "Running SQLFluff fix on $file..."
    sqlfluff fix "dbt/models/$relative_path" --dialect snowflake --templater jinja
    print_colored GREEN "SQLFluff fix completed for $file"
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
sqlfluff_failed_files=()
sql_files_found=false

while IFS= read -r file; do
    if [[ "$file" == dbt/models/*.sql || "$file" == dbt/models/**/*.sql ]]; then
        sql_files_found=true
        if ! run_sqlfluff "$file"; then
            sqlfluff_failed_files+=("$file")
        fi
    fi
done <<< "$changed_files"

if $sql_files_found; then
    ((total_tests++))
    failed_count=${#sqlfluff_failed_files[@]}
    if [ $failed_count -eq 0 ]; then
        ((passed_tests++))
        print_colored GREEN "SQLFluff test PASSED. All files passed lint check."
    else
        print_colored RED "SQLFluff test FAILED. $failed_count file(s) failed lint check:"
        for failed_file in "${sqlfluff_failed_files[@]}"; do
            print_colored RED "  - $failed_file"
        done

        if $run_sqlfluff_fix; then
            print_colored MAGENTA "Running SQLFluff fix on failed files..."
            for failed_file in "${sqlfluff_failed_files[@]}"; do
                run_sqlfluff_fix "$failed_file"
            done
            print_colored GREEN "SQLFluff fix completed. Please review the changes and commit them if satisfied."
        else
            print_colored YELLOW "To automatically fix these issues, run the script with the -f or --fix flag."
        fi
    fi
else
    print_colored YELLOW "No SQL files found to run SQLFluff on. Skipping SQLFluff test."
fi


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
    ((total_tests++))
    if flake8 --config="$ORCHESTRATION_DIR/python_lint/.flake8" "${python_files[@]}"; then
        print_colored GREEN "Congratulations! No Python lint issues were found."
        ((passed_tests++))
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
    "dbt_test/dbt_configs_check.py"
    "dbt_test/dbt_ci_impact_analysis_config_test.py"
    "dbt_test/dbt_model_reference_test.py"
    "dbt_test/dbt_deprecation_test.py"
    # Add more test scripts here
)

# Run each test script
for script in "${test_scripts[@]}"; do
    full_path="$ORCHESTRATION_DIR/$script"
    if [ -f "$full_path" ]; then
        print_colored MAGENTA ""
        print_colored MAGENTA "Running $script..."
        ((total_tests++))
        output=$(CHANGED_FILES="$changed_files" python3 "$full_path" 2>&1)
        exit_code=$?
        echo "Full output of $script:"
        echo "$output"
        if [ $exit_code -eq 0 ]; then
            ((passed_tests++))
            print_colored GREEN "Test passed"
        else
            failed_tests+=("$script")
            print_colored RED "Test failed"
            error_message=$(echo "$output" | sed -n '/ERROR:/,$p')
            if [ -z "$error_message" ]; then
                error_message="$output"  # If no ERROR: line, use full output
            fi
            failed_files="$failed_files\n$script:$error_message"
        fi
    else
        print_colored RED ""
        print_colored RED "Warning: $script not found at $full_path. Skipping."
    fi
done

# run impact analysis script
if [ "$run_impact_analysis" = true ]; then
    print_colored MAGENTA ""
    print_colored MAGENTA "Running dbt_ci_impact_analysis.py..."
    output=$(CHANGED_FILES="$changed_files" python3 "$ORCHESTRATION_DIR/dbt_test/dbt_ci_impact_analysis.py" 2>&1)
    exit_code=$?
    echo "Full output of dbt_ci_impact_analysis.py:"
    echo "$output"
    if [ $exit_code -eq 0 ]; then
        print_colored YELLOW ""
        print_colored YELLOW "Impact analysis test finished, see results above."
    else
        failed_tests+=("dbt_test/dbt_ci_impact_analysis.py")
        print_colored RED ""
        print_colored RED "Impact analysis test failed."
    fi
fi

# Print footer
print_colored CYAN ""
print_colored CYAN "============================================================"
print_colored CYAN "                   Tests Completed                          "
print_colored CYAN "============================================================"

# Print test results
if [ ${#failed_tests[@]} -gt 0 ]; then
    print_colored RED "Failed tests:"

    echo -e "$failed_files" | while IFS= read -r line; do
        if [[ $line == *.py:* ]]; then
            IFS=':' read -r test_script error_message <<< "$line"
            print_colored RED "  • $test_script"
        fi
    done
fi

# Check if SQLFluff failed
if [ ${#sqlfluff_failed_files[@]} -gt 0 ]; then
    print_colored RED "SQLFluff failed for the following files:"
    for file in "${sqlfluff_failed_files[@]}"; do
        print_colored RED "  • $file"
    done
fi

# Check if Python linting failed
if [ ${#python_files[@]} -gt 0 ] && [ $passed_tests -lt $total_tests ]; then
    print_colored RED "Python linting failed"
fi
