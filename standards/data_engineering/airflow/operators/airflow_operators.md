# Airflow Operators

## Intro

This section will approach all Airflow Custom Operators developed by Deel's data platform team. Here, we'll see how to implement these
operators, and which are the pre-requirements to make them work properly.

## Table of Contents

1. [Kubernetes Operator](#1-eks-pod-operator)

## 1. EKS Pod Operator

### Intro

Even if it's not a custom Operator, we are going to add it to this section, especially because there are some specific parameters we must set to make this operator work in Deel's environment. So here, we'll approach the configurations needed to use the `EksPodOperator`, from the Docker image building to the pod release.

### Use Cases

- **To Run Workloads in an Isolated Environment**: As each Kubernetes Pod is an ephemeral container removed after every run, it's an ideal choice when we need specific libraries, os, python, and package versions, this isolation guarantees that these workloads can be executed with no conflicts or interference to the Airflow environment.

- **To Run Resource Intensive Workloads**: Airflow is primarily an orchestration tool, which means that its environment is prepared to handle tasks orchestration and some light workloads that don't impact the Airflow's primary obligations, so whenever we need to run workloads that consume memory (more than a couple of MB), CPU (More than 6 cores), and Disk (More than 1 GB), the `EksPodOperator` is a good option to run these workloads in an isolated way with no interference or resource competition in the Airflow environment.

In short, always when we need or want to run isolated workloads orchestrated by Airflow, we can opt-in to use the `EksPodOperator`, which will give us an isolated and ephemeral environment.

### Docker Image

Well, once we know what is the `EksPodOperator` and when they are recommended to be used, let's now talk about how to use it. Before configuring the operator in itself we must ensure we have a docker image to be specified in the operator configuration params, this image will be used to provision our Kubernetes Pod.

There are two ways to use it, the first one is using a pre-built image, which will provision the Pod and will be able to execute the desired applications; this scenario is a bit simpler once we have thousands of images available in the Docker Public Image Registry - AkA [Docker Hub](https://hub.docker.com/) and its choice is up to the engineers that have a workload to run. Well, at this point, we are going to talk about a bit more specific scenario where the engineers want to run their own applications.

:warning: All information placed here are recommendations, the teams are free to implement their own images once for the Airflow platform the image content doesn't matter, so, these topics are more like recommendations to have reliable and performatic workflows.

- **Create an Image per Application Version**: To have better management of your application versions, we recommend always having an image per application version, which means that for every new release, you need to generate a new version and tag the image, for the current version the tag can be set as `latest` so you will not need to deploy Airflow every time you release a new version of your application.

- **Have an entry point for your Application**: Running commands like `./bash-script.sh` or `python /some/path/file.py` might be quite hard due to relative paths when executed through operator's `cmds` argument, to make it easier we recommend you to create an alias or link to your desired runnable, for example, if you have a python application you can use setup tools along with pip install to create a link for your application run, as in the following example:

```
from setuptools import setup, find_packages

setup(
    name="your-project-name",
    version="0.1",
    packages=find_packages(),
    author="Your Team Name",
    author_email="author-email@deel.com",
    description="Description of your application",
    install_requires=[
        "dependencies of your applications",
    ],
    entry_points={
        "console_scripts": [
            "run_alias_name=package:startup_function"
        ]
    }
)
```

And then, run:

> pip install .

In the same folder as your `setup.py` file.

So, the application will be available to be executed through the command `run_alias_name` bound directly to your Pod's Python modules with no need to point to relative or absolute paths, which makes the operation easier and more reliable.

:warning: These actions must be executed during the image building process.

:warning: It's important to mention that all images used by `EksPodOperator` must be available at Deel's ECR Registry, to learn how to deploy your images to Deel's ECR Registry, you can ask the DevOps team through the Slack channel [#devops-support](https://deel.enterprise.slack.com/archives/C05JFNSP752).

### Operator Configuration

**Sample Airflow** [DAG](https://github.com/letsdeel/data/blob/master/airflow/dags/maintenance/kubernetes/eks_pod_operator_example/__init__.py)


**Source Package**: `airflow.providers.amazon.aws.operators.eks`


**Operator Class**: `EksPodOperator`

To configure the `EksPodOperator` we must provide some parameters, which will guarantee that our Pod is being launched with the desired configurations and within the right environment:

| Parameter            | Required | Default Value       | Description                                                                                                             |
| -------------------- | -------- | ------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| task_id              | `TRUE`   |N/A                  | This is a mandatory parameter required by Airflow, which identifies a task uniquely within a DAG context.               |
| pod_name             | `TRUE`   |N/A                  | This parameter defines the Kubernetes pod name and should be set as {dag_name}-{task_name}-pod.                         |
| cluster_name         | `TRUE`   |deel-prod            | This parameter refers to the Kubernetes cluster to be used and must always be set as `deel-prod`.                       |
| namespace            | `TRUE`   |airflow-mwaa         | This parameter defines to which Kubernetes Namespace the pods will be deployed and must always be set as `airflow-mwaa`.|
| labels               | `TRUE`   |{"dag": "dag_name"}  | These tags are used to track the Kubernetes pods and, by default, must be set with a key containing the DAG name.       |
| image                | `TRUE`   |N/A                  | The name of the docker image to be used to provision the Kubernetes Pod must be informed as the image ARN in ECR.       |
| cmds                 | `FALSE`  |N/A                  | This parameter allows us to pass commands to be executed to the Kubernetes Pod as soon it gets ready. It can be used to execute your application, run specific configuration commands, etc. It's important to remember that complex configurations must be done during the image build, and here, we must provide only simple action commands.|
| service_account_name | `TRUE`   |airflow-mwaa-runner  | This parameter defines the service account used to connect to the Kubernetes service, which must always be set as `airflow-mwaa-runner`. |
| in_cluster           | `TRUE`   | FALSE               | When set as `TRUE`, this parameter will tell `EksPodOperator` to launch the Pod to the same environment as Airflow, as in our case we are using MWAA this parameter must always be set as `False`. |
| on_finish_action     | `TRUE`   | delete_pod          | This parameter is responsible for defining what we need to do with the created Pod after the execution has been finished. The default value for this is `delete_pod`, which will remove the prod from Kubernetes after execution regardless of the execution status, but it can also assume values like: `delete_succeeded_pod`, which deletes the pod only when the execution finishes successfully and `keep_pod` that will keep the pod even after the execution. |
| env_vars             | `FALSE`  | N/A                 | This parameter allows us to specify the environment variables to be set in our Kubernetes Pod, including values coming from Kubernetes secrets, it's defined by a list of objects of type `V1EnvVar`. We can see an example of implementation for this in this [file](https://github.com/letsdeel/data/blob/master/airflow/dags/maintenance/kubernetes/eks_pod_operator_example/defenitions.py). |
| get_logs             | `TRUE`   | TRUE                | This parameter, when set to `TRUE` shows the Kubernetes Pod execution logs to the Airflow task logs, which is useful for seeing the actual behavior of the application running within the Kubernetes Pod.|

#### Sample Code

Here we can see a simple piece of code containing a sample of the implementation of the `EksPodOperator`.

```
from airflow.providers.amazon.aws.operators.eks import EksPodOperator

sample_pod = EksPodOperator(
    task_id="eks-pod-operator-sample-task",
    pod_name="eks-pod-operator-sample-task-pod",
    cluster_name="deel-prod",
    namespace="airflow-mwaa",
    labels={"dag": "sample_dag_eks_pod_operator"},
    image="123456878910.dkr.ecr.eu-west-1.amazonaws.com/my-deel-image-name",
    cmds=["sh", "-c", "echo Hello World; date"],
    service_account_name="airflow-mwaa-runner",
    in_cluster=False,
    on_finish_action="delete_pod",
    env_vars=env_vars,
    get_logs=True,
)
```

### References

- [EKS Pod Operator Documentation](https://registry.astronomer.io/providers/amazon/versions/latest/modules/ekspodoperator)
- [EKS Pod Operator Usage Example](https://github.com/letsdeel/data/blob/master/airflow/dags/maintenance/kubernetes/eks_pod_operator_usage.md)