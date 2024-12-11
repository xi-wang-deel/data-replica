"""
This module defines a custom Airflow cluster policy for DAGs.
It is copied into the $AIRFLOW_HOME/config directory of the MWAA environment by the startup.sh script.
Functions:
    dag_policy(dag: DAG):
        Enforces specific policies on DAGs when parsed by the MWAA scheduler.
        - Disables the schedule interval if the environment is not production.
        - Ensures each DAG has at least one tag.
        - Ensures each DAG has an owner.

Raises:
    AirflowClusterPolicyViolation: If a DAG does not comply with the required policies.
"""

from airflow.models import DAG, Variable
from airflow.exceptions import AirflowClusterPolicyViolation


def dag_policy(dag: DAG):
    """Dag policies: this function is called by the MWAA scheduler when a DAG is parsed."""
    # allowing for the disabling of the DAG policies for testing/patching purposes.
    if Variable.get("disable_dag_policies", "false") == "false":
        # Set the schedule to None if not on prod.
        if Variable.get("airflow_env", "local") != "prod":
            dag.schedule_interval = None
            dag.doc_md = f"**Warning:** {dag.dag_id} Schedule interval has been set to None. This is a DEV environment."

        # Rasing an import error if the DAG has no tags
        if not dag.tags:
            raise AirflowClusterPolicyViolation(
                f"DAG {dag.dag_id} has no tags. At least one tag required. File path: {dag.fileloc}"
            )

        # Rasing an import error if the DAG has no owners
        if not dag.owner:
            raise AirflowClusterPolicyViolation(
                f"""DAG {dag.dag_id} has no owners defined. Make sure that your DAG has an owner.
                Add one by calling get_owner("your_team_name") in the default_args.
                File path: {dag.fileloc}"""
            )
