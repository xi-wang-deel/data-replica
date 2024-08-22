import yaml


def get_owner(owner_name) -> str:
    """
    Get a DAG owner full name and team
    """
    for group in dag_owners["groups"]:
        if group["name"] == owner_name:
            return group["owner"]["name"]

    raise KeyError(f"The name {owner_name} not found in dbt/models/groups.yml")


def get_owner_slack_id(owner_name) -> str:
    """
    Get a DAG owner Slack ID
    """
    for group in dag_owners["groups"]:
        if group["owner"]["name"] == owner_name:
            slack_id = group["owner"]["slack_group_id"]
            return slack_id if slack_id != "TBD" else None

    return None


with open("dbt/models/groups.yml") as file:
    dag_owners = yaml.safe_load(file)
