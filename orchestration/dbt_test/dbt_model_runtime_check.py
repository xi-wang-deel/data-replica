import json
import os
import sys
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr


def get_model_runtime(changed_files: list):
    """
    Processes the results of a dbt run to identify and log the execution times of
    modified models. The function:
    - Extracts model names from a list of changed files, focusing on files that
      are dbt models ending with a `.sql` suffix.
    - Reads the run results from a JSON file (`run_results.json`).
    - Iterates through the run results to check if any of the models match the
      modified models extracted from the changed files.
    - Filters out models whose execution time exceeds a specified threshold (e.g.,
      150 seconds).
    - Sorts the results by execution time in descending order.
    - Logs a formatted message listing the models and their execution times if
      they exceed the threshold. If no models exceed the threshold, a different
      message is logged indicating no issue.
    """
    run_results_path = "dbt/target/run_results.json"
    dbt_models_path = 'dbt/models'
    ending_file_suffix = '.sql'
    time_threshold = 180  # time threshold in seconds

    changed_model_names = []

    for file in changed_files:
        if file.startswith(dbt_models_path) and file.endswith(ending_file_suffix):
            # get model name without path and suffix
            model_name = os.path.basename(file).replace(ending_file_suffix, '')
            changed_model_names.append(model_name)

    if not os.path.exists(run_results_path):
        log.info("No run results file present.")
        return

    with open(run_results_path, "r") as file:
        run_results = json.load(file)

    model_data = []

    for model in changed_model_names:
        # loop for run results for modified models
        for node in run_results["results"]:
            run_model = node.get('relation_name')
            if run_model:  # split relation name to utilize third part
                model_parts = run_model.split('.')
                if len(model_parts) > 2:
                    run_model = '.'.join(model_parts[2:])

                # only operate on nodes matching modified model
                if run_model == model:
                    run_time = node.get('execution_time')
                    if run_time is None:
                        time_str = "Unknown execution time"
                        runtime_value = float('inf')  # sorts null run time at top of output
                    else:
                        if run_time < 60:
                            time_str = f"{run_time:.2f} secs"
                        elif run_time < 3600:
                            minutes = int(run_time // 60)
                            seconds = run_time % 60
                            time_str = f"{minutes} min and {seconds:.2f} secs"
                        else:
                            hours = int(run_time // 3600)
                            minutes = int((run_time % 3600) // 60)
                            time_str = f"{hours} hrs and {minutes} mins"

                        runtime_value = run_time

                    if runtime_value > time_threshold:
                        model_message = (
                            f"- {model:<10} | {time_str}"
                        )
                        model_data.append((runtime_value, model_message))

    # sort by runtime in descending order
    model_data.sort(reverse=True, key=lambda x: x[0])

    # build the final message
    if model_data:
        message = "\n\nSee below for runtime for modified dbt models exceeding 3 minutes:\n"
        message += "```\n" + "\n".join(msg for _, msg in model_data) + "\n```"
        comment_on_pr(comment_body=message)
    else:
        message = "No modified models have runtime exceeding 3 minutes."
        log.info(message)


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        get_model_runtime(changed_files=changed_files)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
