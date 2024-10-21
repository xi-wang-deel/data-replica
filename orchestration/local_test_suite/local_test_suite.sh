#!/bin/bash

# -----------------------------
# Environment Setup
# -----------------------------

# Get the directory of this script
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

# Get the parent directory (orchestration)
ORCHESTRATION_DIR="$(dirname "$SCRIPT_DIR")"

# Paths
PYTHON_LINT_REQUIREMENTS="$ORCHESTRATION_DIR/python_lint/requirements.txt"
PYTHON_FLAKE8="$ORCHESTRATION_DIR/python_lint/.flake8"
DBT_CHECK_SCRIPT="$ORCHESTRATION_DIR/run_dbt_checks_pkg/run_dbt_checks/main.py"
IMPACT_ANALYSIS_SCRIPT="$ORCHESTRATION_DIR/dbt_test/dbt_ci_impact_analysis.py"
IMPACT_ANALYSIS_CONFIG_SCRIPT="$ORCHESTRATION_DIR/dbt_test/dbt_ci_impact_analysis_config_test.py"

# Initialize flags and variables
run_dbt_parse=false
run_sqlfluff_fix=false
run_impact_analysis=false
dbt_dir=""
lint_failed=false

# Define ANSI color codes
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
MAGENTA="\033[35m"
CYAN="\033[36m"
WHITE="\033[37m"
RESET="\033[0m"

# -----------------------------
# Command-Line Argument Parsing
# -----------------------------

# Command-Line Argument Parsing
while [[ $# -gt 0 ]]; do
  case $1 in
    -p|--parse) run_dbt_parse=true ;;
    -f|--fix) run_sqlfluff_fix=true ;;
    --dbt-dir) dbt_dir="$2"; shift ;;
    -i|--impact) run_impact_analysis=true ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
  shift
done

# -----------------------------
# Function Definitions
# -----------------------------

# Function to print colored output
print_colored() {
    local color message color_code

    color=$(echo "$1" | tr '[:lower:]' '[:upper:]')  # Convert to uppercase
    message="${@:2}"  # Get the message

    # Map color names to ANSI codes
    case $color in
        RED)    color_code=$RED ;;
        GREEN)  color_code=$GREEN ;;
        YELLOW) color_code=$YELLOW ;;
        BLUE)   color_code=$BLUE ;;
        MAGENTA) color_code=$MAGENTA ;;
        CYAN)   color_code=$CYAN ;;
        WHITE)  color_code=$WHITE ;;
        *)      color_code=$WHITE ;;  # Default to white
    esac

    # Print the colored message
    echo -e "${color_code}${message}${RESET}"
}

# Function to run dbt parse
run_dbt_parse() {
    if [ -z "$dbt_dir" ]; then
        print_colored RED "Error: dbt directory not specified. Use --dbt-dir to specify the directory."
        exit 1
    fi

    print_colored MAGENTA "Running dbt parse in $dbt_dir..."
    pushd "$dbt_dir" > /dev/null || exit 1

    if dbt parse --quiet; then
        print_colored GREEN "dbt parse completed successfully."
    else
        print_colored RED "dbt parse failed. Exiting script."
        popd > /dev/null || exit 1
        exit 1
    fi

    popd > /dev/null || exit 1
}


# Function to run SQLFluff lint on a file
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

# Function to lint Python files
lint_python_files() {
    local python_files=("$@")
    lint_failed=false

    if [ ${#python_files[@]} -gt 0 ]; then
        print_colored MAGENTA "Checking requirements for Python Lint"
        if ! pip3 freeze | grep -q -f "$PYTHON_LINT_REQUIREMENTS"; then
            print_colored MAGENTA "Installing linting requirements..."
            pip3 -q install -r "$PYTHON_LINT_REQUIREMENTS"
        else
            print_colored GREEN "Linting requirements already installed."
        fi

        print_colored MAGENTA "Running Flake8..."
        if flake8 --config="$PYTHON_FLAKE8" "${python_files[@]}"; then
            print_colored GREEN "Congratulations! No Python lint issues were found."
        else
            print_colored RED "Lint issues were found. Please fix them and try again."
            lint_failed=true
        fi
    fi

    if $lint_failed; then
        return 1  # Return non-zero if linting failed
    else
        return 0  # Return 0 if linting passed
    fi
}

# -----------------------------
# Main Execution
# -----------------------------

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
echo
print_colored YELLOW "Total number of changed files: $total_files"

# -----------------------------
# Run SQLFluff Linting
# -----------------------------

echo
print_colored CYAN "============================================================"
print_colored CYAN "                   Running SQL Lint                         "
print_colored CYAN "============================================================"

# Run SQLFluff on changed SQL files in dbt/models/
print_colored MAGENTA "Running SQLFluff on changed SQL files (dbt models)..."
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
    failed_count=${#sqlfluff_failed_files[@]}
    if [ $failed_count -eq 0 ]; then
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
    print_colored YELLOW "No SQL files found to run SQLFluff on."
    print_colored YELLOW "Skipping SQLFluff test."
fi

# -----------------------------
# Run Python Linting
# -----------------------------

echo
print_colored CYAN "============================================================"
print_colored CYAN "                   Running Python Lint                      "
print_colored CYAN "============================================================"

python_files=()
python_files_found=false
print_colored MAGENTA "Running changed Python lint on files..."

while IFS= read -r file; do
    if [[ "$file" == *.py ]]; then
        python_files_found=true
        print_colored GREEN "  • $file"
        python_files+=("$file")
    fi
done <<< "$changed_files"
echo

if $python_files_found; then
    lint_python_files "${python_files[@]}"
    if [ $? -ne 0 ]; then
        print_colored RED "Python linting failed."
    fi
else
    print_colored YELLOW "No Python files found to run lint on."
fi

# -----------------------------
# Run dbt Checks
# -----------------------------

echo
print_colored CYAN "============================================================"
print_colored CYAN "                   Running dbt Checks                       "
print_colored CYAN "============================================================"

# Run dbt parse if flag is set
if [ "$run_dbt_parse" = true ]; then
    run_dbt_parse
fi

# Define the path to the dbt checks script
dbt_check_script="$DBT_CHECK_SCRIPT"

# Create a space-separated list of files to pass as an argument
file_list="$changed_files"  # Assuming `changed_files` is defined and contains your list

if [ -f "$dbt_check_script" ]; then
    print_colored MAGENTA "Running dbt Check script..."

    # Initialize variables
    failed=false

    # Run the Python script with unbuffered output (-u) and the -l argument for the list of files
    while IFS= read -r line || [ -n "$line" ]; do
        echo "$line"  # Output each line immediately

        # Check for failure markers in output
        if [[ "$line" == *"ERROR:"* ]] || [[ "$line" == *"failed"* ]]; then
            failed=true
        fi
    done < <(python3 -u "$dbt_check_script" -l $file_list 2>&1)

    exit_code=$?  # Capture the actual exit code of the Python script

    # Check if the script failed either by exit code or by detecting errors
    if [ $exit_code -ne 0 ] || [ "$failed" = true ]; then
        failed=true
    fi
else
    print_colored RED "\nWarning: dbt Check script not found at $dbt_check_script. Skipping."
fi

# -----------------------------
# Run Impact Analysis (if enabled)
# -----------------------------

if [ "$run_impact_analysis" = true ]; then

    echo
    print_colored CYAN "============================================================"
    print_colored CYAN "            Running Additional Impact Analysis              "
    print_colored CYAN "============================================================"

    print_colored MAGENTA "Running dbt_ci_impact_analysis_config_test.py..."
    output=$(CHANGED_FILES="$changed_files" python3 "$IMPACT_ANALYSIS_CONFIG_SCRIPT" 2>&1)
    exit_code=$?
    echo "Full output of dbt_ci_impact_analysis_config_test.py:"
    echo "$output"
    if [ $exit_code -eq 0 ]; then
        print_colored GREEN "Impact analysis config test passed.."
        echo
    else
        echo
        print_colored RED "Impact analysis config test failed."
    fi

    if [ $exit_code -eq 0 ]; then
        print_colored MAGENTA "Running dbt_ci_impact_analysis.py..."
        output=$(CHANGED_FILES="$changed_files" python3 "$IMPACT_ANALYSIS_SCRIPT" 2>&1)
        exit_code=$?
        echo "Full output of dbt_ci_impact_analysis.py:"
        echo "$output"
        if [ $exit_code -eq 0 ]; then
            echo
            print_colored YELLOW "Impact analysis test finished, see results above."
        else
            echo
            print_colored RED "Impact analysis test failed."
        fi
    fi
fi

# -----------------------------
# Summary and Exit Codes
# -----------------------------

# Print footer
echo
print_colored CYAN "============================================================"
print_colored CYAN "                   Tests Completed                          "
print_colored CYAN "============================================================"

# Initialize overall failure flag
overall_failed=false

# Check if SQLFluff failed
if [ ${#sqlfluff_failed_files[@]} -gt 0 ]; then
    print_colored RED "SQLFluff failed"
    overall_failed=true
fi

if $run_sqlfluff_fix; then
    print_colored GREEN "SQLFluff fix applied"
fi

# Check if Python linting failed
if $python_files_found && $lint_failed; then
    print_colored RED "Python linting failed"
    overall_failed=true
fi

# Check if dbt checks failed
if [ "$failed" = true ]; then
    print_colored RED "dbt Checks failed"
    overall_failed=true
fi

#If no failure, print passing message
if [ "$overall_failed" = false ]; then
    print_colored GREEN "All checks passed successfully"
fi

# always use exit code 0
exit 0
