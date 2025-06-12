from deel_custom_packages.utils.dbt_utils import DBT_HOME
import yaml


def get_owner(owner_name) -> str:
    """
    Get a DAG owner full name and team
    """
    dag_owners = open_dag_owners()
    for group in dag_owners["groups"]:
        if group["name"] == owner_name:
            return group["owner"]["name"]

    raise KeyError(f"The name {owner_name} not found in dbt/models/groups.yml")


def get_owner_slack_id(owner_name: str, object: str = "slack_group_id") -> str:
    """
    Get a DAG owner Slack ID
    """
    dag_owners = open_dag_owners()
    for group in dag_owners["groups"]:
        if group["owner"]["name"] == owner_name:
            slack_id = group["owner"][object]
            return slack_id if slack_id != "TBD" else None

    return None


def open_dag_owners():
    owners_file = f"{DBT_HOME}/models/groups.yml"
    dag_owners = None
    try:
        with open(owners_file) as file:
            dag_owners = yaml.safe_load(file)

    except FileNotFoundError:
        print(f"Could not find {owners_file}, check the DBT_HOME environment variable")
    except Exception as e:
        print(f"An error occurred while opening {owners_file}: {e}")

    return dag_owners
