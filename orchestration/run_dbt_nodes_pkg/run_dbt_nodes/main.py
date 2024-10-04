import subprocess
import argparse
import os


def get_changed_models():
    """
    Returns a list of changed dbt models. This will also include models who's docs have been changed.
    """
    result = subprocess.run(
        "git diff --name-only master && git ls-files --others --exclude-standard",
        shell=True, capture_output=True, text=True
    )

    # Capture the output
    changed_files = result.stdout.strip().splitlines()

    exclusions = [
        "dbt/models/groups.yml",
    ]

    changed_models = [f for f in changed_files if f.startswith("dbt/") and f not in exclusions]

    models = [os.path.splitext(os.path.basename(f))[0] for f in changed_models]

    return models


def run_dbt(
        models: list,
        command: str,
        full_refresh: bool = False,
        all_parents: bool = False,
        all_children: bool = False,
        parents_depth: int = 0,
        children_depth: int = 0
        ):
    """
    Run changed dbt models.
    """
    model_selection = []

    for model in models:
        selection = model
        if all_parents:
            selection = f"+{selection}"
        elif parents_depth > 0:
            selection = f"{parents_depth}+{selection}"

        if all_children:
            selection = f"{selection}+"
        elif children_depth > 0:
            selection = f"{selection}+{children_depth}"

        model_selection.append(selection)

    model_selection_str = " ".join(model_selection)
    full_refresh_str = "--full-refresh" if full_refresh else ""
    command = (
        f"dbt {command} {full_refresh_str} --use-experimental-parser --no-write-json"
        f" --select {model_selection_str} --cache-selected-only"
    )

    print(f"Running dbt command: {command}")
    subprocess.run(command, shell=True)


def main():
    parser = argparse.ArgumentParser(description="Run dbt models based on changed files.")
    parser.add_argument("-fr", "--full-refresh", action="store_true", help="Run a full refresh")
    parser.add_argument(
        "-cm", "--command", type=str, default="build",
        help="dbt command to run (build, run, test etc). Defaults to build.")
    parser.add_argument("-ap", "--all-parents", action="store_true", help="Run all upstream dependencies (parents)")
    parser.add_argument("-ac", "--all-children", action="store_true", help="Run all downstream dependencies (children)")
    parser.add_argument(
        "-p",
        "--parents",
        type=int,
        default=0,
        help="""
            Specify parent depth e.g run_dbt_nodes -p 2 will run the model and two levels of upstream dependencies.
            """
        )
    parser.add_argument(
        "-c",
        "--children",
        type=int,
        default=1,
        help="""
            Specify children depth e.g run_dbt_nodes -c 2 will run the model and two levels of downstream dependencies.
            Defaults to 1.
            """
        )

    args = parser.parse_args()

    models = get_changed_models()

    if not models:
        print("No dbt models have changed.")
        return

    run_dbt(
        models=models,
        full_refresh=args.full_refresh,
        command=args.command,
        all_parents=args.all_parents,
        all_children=args.all_children,
        parents_depth=args.parents,
        children_depth=args.children
    )


if __name__ == "__main__":
    main()
