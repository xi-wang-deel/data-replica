import json
import os
import sys
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr
from orchestration.utils.snowflake_utils import execute_query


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
    - For offending queries, execute a query against snowflake for the query performance stats.
    - Logs a formatted message listing the models, their execution times, and the top 3 worst
      performing nodes. If no models exceed the threshold, a different message is logged indicating no issue.
    """
    run_results_path = "dbt/target/run_results.json"
    dbt_models_path = 'dbt/models'
    ending_file_suffix = '.sql'
    time_threshold = 180  # time threshold in seconds
    snowflake_organization_id = os.getenv("DATA_PROD_DOPPLER_SNOWFLAKE_ORGANIZATION_ID")
    snowflake_account_id = os.getenv("DATA_PROD_DOPPLER_SNOWFLAKE_ACCOUNT_ID")

    if not snowflake_organization_id or not snowflake_account_id:
        log.error("Snowflake organization or account ID is not set. Please ensure the secrets are configured.")
        sys.exit(1)

    snowflake_base_url = (
        f"https://app.snowflake.com/"
        f"{snowflake_organization_id}/"
        f"{snowflake_account_id}/"
        f"#/compute/history/queries/"
    )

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
                    response = node.get('adapter_response')
                    query_id = response.get('query_id') if response else None
                    query_url = f"{snowflake_base_url}{query_id}/detail"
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

                    operator_stats_output = []
                    if runtime_value > time_threshold and query_id:
                        operator_stats_query = f"""
                            select
                                operator_type,
                                (execution_time_breakdown['overall_percentage']::float * 100) as overall_percentage
                            from table(get_query_operator_stats('{query_id}'))
                            where
                                overall_percentage != 100
                                and overall_percentage != 0
                            order by overall_percentage desc
                            limit 3;
                        """

                        operator_stats = execute_query(query=operator_stats_query, returns_results=True)

                        operator_stats_output = [
                            f"  - {row['OPERATOR_TYPE']}: {row['OVERALL_PERCENTAGE']:.0f}%"
                            for row in operator_stats
                        ]

                        model_message = f"- {model:<10} | {time_str} | [query profile]({query_url})"
                        if operator_stats_output:
                            model_message += "\n" + "\n".join(operator_stats_output)

                        model_data.append((runtime_value, model_message))

    # sort by runtime in descending order
    model_data.sort(reverse=True, key=lambda x: x[0])

    # build the final message
    if model_data:
        message = "\n\nSee below for runtime for modified dbt models exceeding 3 minutes:\n"
        message += "\n" + "\n\n".join(msg for _, msg in model_data) + "\n"
        message += "\nPlease review the query profiles above and make the necessary optimizations."
        log.info(message)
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
