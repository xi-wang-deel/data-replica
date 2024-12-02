## Example DAG

Below is an example DAG that demonstrates how to use the `EksPodOperator` to run a simple pod on an EKS cluster.

```python
from airflow.providers.amazon.aws.operators.eks import EksPodOperator
from airflow import DAG
from datetime import datetime
from eks_pod_operator_example.defenitions import env_vars

default_args = {
    "owner": "data-team",
    "depends_on_past": False,
    "provide_context": True,
}

with DAG(
    dag_id="eks_pod_operator_simple",
    schedule_interval=None,
    tags=["manual", "eks_pod_operator"],
    default_args=default_args,
    description="A simple DAG demonstrating EksPodOperator usage",
    start_date=datetime.now(),
    catchup=False,
) as dag:
    simple_pod = EksPodOperator(
        task_id="eks-pod-operator-simple",
        pod_name="eks-pod-operator-simple-pod",
        cluster_name="deel-prod",
        namespace="airflow-mwaa",
        labels={"dag": "eks_pod_operator_simple"},
        image="974360507615.dkr.ecr.eu-west-1.amazonaws.com/deel-aws-cli:anonym-backup",
        cmds=["sh", "-c", "echo Hello World; date"],
        service_account_name="airflow-mwaa-runner",
        in_cluster=False,
        on_finish_action="delete_pod",
        env_vars=env_vars,
        get_logs=True,
    )
```
