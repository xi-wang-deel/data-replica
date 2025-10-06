import os
import sys
import time
import logging
import looker_sdk
from looker_sdk import models
from termcolor import colored

from orchestration.utils.github_utils import BColors, get_pr_files, exe_cmd
from orchestration.utils.secrets import (
    SOURCE_BRANCH,
    PR_NUMBER,
    LOOKER_USERS,
)

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s: %(message)s"
)
log = logging.getLogger(__name__)
sdk = looker_sdk.init40()

PROJECT_ID = "deel"
DB_ATT = "analytics_db"
DB_ATT_ID = "14"
SPECTACLES_TESTS = ["lookml", "content", "sql"]  # 'assert'
USER_ID = str()


def main():
    global USER_ID

    pr_files: dict = get_pr_files(["dbt", "looker"])
    model_names, views_paths, explore_paths = new_looker_files(pr_files.get("looker"))
    dbt_models = new_dbt_files(pr_files.get("dbt"))

    if not model_names and not views_paths and not explore_paths and not dbt_models:
        log.info(colored("\nNo changes to test", "green"))
        return

    USER_ID = set_drone_user(pr_files.get("dbt"))
    sync_looker()

    explore_names = get_objs_from_files(explore_paths, "explore")
    view_names = get_objs_from_files(views_paths, "view")

    try:
        model_explores = get_model_explores(view_names, dbt_models)
    except Exception as e:
        time.sleep(30)
        open_looker_user(USER_ID)
        log.error(e)
        sys.exit(
            colored(
                "Oops.. There was an error with the API, please try again in a bit",
                "red",
            )
        )

    if dbt_models and (
        not model_explores
        or (model_explores and not [v for v in model_explores if v[0] == "dbt"])
    ):
        log.warning(
            colored("\nNo models were found for these objects:\n", "yellow")
            + BColors.BOLD
            + "dbt models:\n"
            + BColors.ENDC
            + "\n".join(dbt_models)
            + "\n"
        )

    if view_names and (
        not model_explores
        or (model_explores and not [v for v in model_explores if v[0] == "view"])
    ):
        open_looker_user(USER_ID)
        sys.exit(
            colored("\nNo models were found for these objects:\n", "red")
            + "Check the model configuration\n"
            + BColors.BOLD
            + "looker views:\n"
            + BColors.ENDC
            + "\n".join(view_names)
            + "\n"
        )

    obj_str = ""
    if model_names:
        obj_str += " ".join([f"{m}/* " for m in model_names])

    if explore_names:
        obj_str += " ".join([f"*/{e} " for e in explore_names])

    if model_explores:
        obj_str += " ".join([v[1] for v in model_explores])

    no_eor_objs = " ".join(
        [obj for obj in obj_str.split() if "eor" not in obj.lower()]
    ).strip()

    if obj_str and not no_eor_objs:
        open_looker_user(USER_ID)
        log.info(
            colored(
                "\nThere were only EOR changes, but these will not be tested!", "yellow"
            )
        )
        exit()

    obj_str = no_eor_objs

    if not obj_str.strip() and not view_names:
        open_looker_user(USER_ID)
        log.info(
            colored(
                "\nNo changes to test. The dbt model found is not used in Looker",
                "green",
            )
        )
        exit()

    log.info(
        BColors.BOLD
        + "\nValidating the following model/explores:\n"
        + BColors.ENDC
        + "\n".join(obj_str.split())
        + "\n"
    )

    cmd_common = f"--project {PROJECT_ID} --branch {SOURCE_BRANCH} --remote-reset"
    error_code = False
    out_cmd = ""

    try:
        for test in SPECTACLES_TESTS:
            cmd = f"spectacles {test} {cmd_common};"
            if test == "sql":
                cmd = cmd.replace(";", " --runtime-threshold 5 --concurrency 30;")

            if test != "lookml":
                cmd = cmd.replace(";", f" --explores {obj_str};")

            returncode, out_ = exe_cmd("spectacles.sh", cmd, False)

            if test == "sql" and returncode != 0:
                out_cmd += BColors.BOLD + colored(
                    "\n\nThere might be more SQL errors!\n", "yellow"
                )
                out_cmd += colored(
                    "Run this command to get the SQL errors locally:\n", "yellow"
                )
                out_cmd += f"spectacles sql {cmd_common} --mode hybrid"
                out_cmd += " --explores" + BColors.ENDC + " [model/explore]\n"
                error_code = True

            if test == "content" and returncode != 0:
                out_cmd += BColors.BOLD + colored(
                    "\nWARNING - Content validation faild!\n", "yellow"
                )
                out_cmd += "Please check the errors below!\n" + BColors.ENDC

            out_cmd += "\n" + out_
    except Exception as e:
        raise SystemExit(
            colored(f"\nThere was an error while validating lookml!\n{e}", "red")
        )
    finally:
        open_looker_user(USER_ID)

    if error_code:
        sys.exit(
            BColors.BOLD
            + "\n***** Oops.. something failed: *****\n"
            + BColors.ENDC
            + out_cmd
        )
    else:
        log.info(f"\n{out_cmd}")

    exit()  # Force drone to close the step


def sync_looker():
    """Sync Looker's branch to remote repo"""
    log.info("Syncing Looker branch")

    # Connect to PR Branch in looker
    sdk.update_session(body=models.WriteApiSession(workspace_id="dev"))
    sdk.update_git_branch(PROJECT_ID, body=models.WriteGitBranch(name=SOURCE_BRANCH))

    active_branch = sdk.git_branch(PROJECT_ID)
    log.info(colored("Using branch: " + active_branch.name, "green"))

    # make sure that looker's brach matches github's
    sdk.reset_project_to_remote(PROJECT_ID)
    return


# def validate_project() -> bool:
#     log.info('Validating lookml')

#     try:
#         errors = sdk.validate_project(PROJECT_ID).errors
#         if not errors:
#             log.info('No validation errors found!')
#             return True
#     except Exception as e:
#         time.sleep(30)
#         log.error(e)
#         return False

#     err_meg = ' Found {} lookml validation errors '.format(len(errors))
#     fills = '=' * ((80 - len(err_meg)) //2)
#     log.error('\n\n' + fills + BColors.BOLD + \
#         colored(err_meg, 'red') + BColors.ENDC + fills + '\n\n')

#     for err in errors:
#         print(
#             colored(f'\n{BColors.BOLD}{err.message}{BColors.ENDC}\n', 'red') +
#             colored('File:', 'red') + err.file_path + '\n' +
#             colored('Line:', 'red') + str(err.line_number) + '\n'
#         )

#     return False


def open_looker_user(USER_ID: str) -> None:
    """Set the db user attribute value to open"""
    user_att_val = sdk.set_user_attribute_user_value(
        USER_ID, DB_ATT_ID, body=models.WriteUserAttributeWithValue(value="open")
    )
    assert user_att_val.value == "open"
    return


def set_drone_user(dbt_models: list) -> str:
    """Get an available drone user and set env vars"""
    pr_db = "ANALYTICS"
    if dbt_models:
        pr_db = f"PR{PR_NUMBER}_{pr_db}"

    drone_user = None
    while not drone_user:
        drone_users = sdk.search_users_names(pattern="drone%")
        for user in drone_users:
            user_name = user.first_name
            USER_ID = user.id

            if user_name not in LOOKER_USERS:
                log.warning(
                    colored(
                        f"Picked up invalid user: {user_name}. Try rebasing", "yellow"
                    )
                )
                continue

            user_val = sdk.user_attribute_user_values(
                USER_ID, user_attribute_ids=models.DelimSequence([int(DB_ATT_ID)])
            )[0]

            assert user_val.name == DB_ATT
            if not user_val.value == "open":
                log.info(
                    colored(
                        f"User {user_name} is already connected to {user_val.value}",
                        "yellow",
                    )
                )
                if user_val.value == "ANALYTICS":
                    log.info(f"Opening User {user_name}")
                    open_looker_user(USER_ID)
                continue

            user_att_val = sdk.set_user_attribute_user_value(
                USER_ID, DB_ATT_ID, body=models.WriteUserAttributeWithValue(value=pr_db)
            )

            if user_att_val.value == pr_db:
                drone_user = user_name
                break

        if not drone_user:
            log.info("There are no Drone users available. Sleeping!")
            time.sleep(15)

    if drone_user not in LOOKER_USERS:
        sys.exit(
            colored(
                f'The credentials for the drone user "{drone_user}" were not found.',
                "red",
            )
        )

    log.info(
        colored(f'Using user: "{drone_user}" and db: "{pr_db}" to test lookml', "green")
    )

    user_keys = LOOKER_USERS[drone_user]

    # Spectacles
    os.environ["LOOKER_CLIENT_ID"] = user_keys["client_id"]
    os.environ["LOOKER_CLIENT_SECRET"] = user_keys["client_secret"]

    return USER_ID


def new_looker_files(files: list) -> tuple:
    """Filter the looker files from the pull request"""
    if not files:
        return ([],) * 3

    models, views, explores = [], [], []
    for file in files:
        if file["status"] == "removed":
            continue

        file_parts = file["filename"].split("/")

        if file_parts[0] == "looker" and file_parts[-1][-5:] == ".lkml":
            if file_parts[-1].split(".")[-2] == "model":
                models.append(file_parts[-1].split(".")[0])

            if file_parts[-1].split(".")[-2] == "view":
                views.append(file["filename"])

            if file_parts[-1].split(".")[-2] == "explore":
                explores.append(file["filename"])

    return (models, views, explores)


def new_dbt_files(files: list) -> list:
    """Filter the dbt files from the pull request"""
    dbt_models = []
    if not files:
        return dbt_models

    for file in files:
        file_parts = file["filename"].split("/")
        if (
            len(file_parts) > 2
            and file_parts[2] == "analytics"
            and file_parts[-1][-4:] == ".sql"
        ):
            dbt_models.append(file_parts[-1][:-4].lower())

    return dbt_models


def get_objs_from_files(file_names: list, obj_type: str) -> list:
    "Get the view or explorer names from .lkml files"
    obj_names = []
    if not file_names:
        return obj_names

    for file in file_names:
        f = open(file, "r")
        lines = f.readlines()
        f.close()

        view_name_next_line = False
        for line in lines:
            if f"{obj_type}:" in line:
                if len(line.strip()) > 5:
                    obj_names.append(line.split(":")[1].replace("{", "").strip())
                else:
                    view_name_next_line = True
                    continue

            if view_name_next_line and line.strip() != "":
                obj_names.append(line.replace("{", "").strip())
                view_name_next_line = False

    return obj_names


def get_model_explores(views: list, dbt_models: list) -> list:
    """Get a list of model/explore to test"""
    model_exp = list()
    if not views and not dbt_models:
        return model_exp

    models = [model.name for model in sdk.all_lookml_models()]
    for model in models:
        model_explores = sdk.lookml_model(model).explores

        for model_explore in model_explores:
            explore = sdk.lookml_model_explore(
                lookml_model_name=model, explore_name=model_explore.name
            )

            if views and any(1 for s in explore.scopes if s in views):
                model_exp.append(("view", f"{model}/{model_explore.name}"))

            if views and any(1 for j in explore.joins if j["from"] in views):
                model_exp.append(("view", f"{model}/{model_explore.name}"))

            if dbt_models and any(1 for s in explore.sets if s.name in dbt_models):
                model_exp.append(("dbt", f"{model}/{model_explore.name}"))

            if dbt_models and explore.sql_table_name:
                sql_table_name = (
                    explore.sql_table_name.lower().replace('"', "").split()[0]
                )
                if "." in sql_table_name:
                    sql_table_name = sql_table_name.split(".")[1]

                if sql_table_name in dbt_models:
                    model_exp.append(("dbt", f"{model}/{model_explore.name}"))

            time.sleep(1.5)
        time.sleep(1)

    return model_exp


if __name__ == "__main__":
    main()
