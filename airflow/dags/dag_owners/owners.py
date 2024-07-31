def get_owner(owner_name) -> str:
    """
    Get a DAG owner full name and team
    """
    owner = dag_owners[owner_name]
    return f"{owner['name']}"


dag_owners = {
    "data_platform": {
        "name": "Data Platform",
        "slack_id": "S06H6R3UG7K",
        },
    "onboarding_analytics": {
        "name": "HR Engage & Onboarding Analytics",
        "slack_id": "S0585GWCPM1",
        },
    "data_science": {
        "name": "Data Science",
        "slack_id": "S057Z4R67V4",
        },
}
