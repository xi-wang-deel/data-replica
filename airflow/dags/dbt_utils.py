import json
from typing import Optional

from airflow.models import Variable
from airflow.models.dag import DagContext
from airflow.utils.task_group import TaskGroup
from airflow.operators.bash import BashOperator
from airflow.models.taskmixin import TaskMixin
from airflow.providers.amazon.aws.hooks.s3 import S3Hook
from airflow.models.baseoperator import BaseOperator

DBT_HOME = Variable.get('dbt_home')
DBT_CONFIG = f'--profiles-dir {DBT_HOME} --project-dir {DBT_HOME}'


def get_manifest():
    """
    Get manifest json from s3
    """
    bucket_name = Variable.get('s3_bucket')
    key_folder = Variable.get('s3_dbt_folder')
    s3 = S3Hook(aws_conn_id='s3_conn')

    manifest_file = s3.read_key(
        key=key_folder + '/manifest.json', 
        bucket_name=bucket_name
    )
    return json.loads(manifest_file)


class DbtTaskGenerator(TaskMixin):
    """
    A Task that uses the dbt manifest.json file to map all the task dependencies.
    
    :param dag: a parent Airflow DAG where the dbt taks belong.
    :type dag: Airflow DAG.
    
    :param tag: a dbt tag.
    :type tag: string.
    """

    parent_ui_color = '#DBE0E6'
    child_ui_color = '#D7EAFF'

    def __init__(
        self, 
        dag: Optional["DAG"] = None, 
        tag: str = '',
        **kwargs
    ):
        super().__init__(**kwargs)
        self.dag = dag or DagContext.get_current_dag()
        self.tag = tag

        self.data = get_manifest()
        self.nodes = self._filter_nodes()
        self.dbt_tasks = self._prep_tasks()
        
    
    def map_tasks(self, upstream: BaseOperator=None, downstream: BaseOperator=None) -> None:
        """Creates all of the DAG's mappings"""
        if downstream: dependencies = set()

        for node in self.nodes:
            # Set dependency to run tests on a model after model runs finishes
            schema_test = node.replace('model', 'schema_test')
            data_test = node.replace('model', 'data_test')
            self.dbt_tasks[node] >> self.dbt_tasks[schema_test] >> self.dbt_tasks[data_test]
            
            # Set all model -> model dependencies
            upstream_nodes = self.data['nodes'][node]['depends_on']['nodes']

            for upstream_node in upstream_nodes:
                if upstream_node.split('.')[0] == 'model' and upstream_node in self.nodes:
                    self.dbt_tasks[upstream_node] >> self.dbt_tasks[node]

                    if downstream: dependencies.add(upstream_node)

            # Set upstream nodes
            if upstream and not [up for up in upstream_nodes if up in self.nodes]:
                upstream >> self.dbt_tasks[node]

        # Set downstream nodes
        if downstream:
            for node in self.nodes:
                if node not in dependencies:
                    self.dbt_tasks[node] >> downstream

        return


    def _make_dbt_task(self, node: str, group: TaskGroup, dbt_action: str, flag: str='') -> BashOperator:
        """Returns an Airflow operator either run and test an individual model"""
        model = node.split('.')[-1]
        flag_name = flag.replace('--','_')
        if dbt_action != 'run': node = node.replace('model', dbt_action + flag_name)

        return BashOperator(
            task_id=node.replace('.snowflake',''),
            task_group=group,
            bash_command=f'dbt {dbt_action} {flag} --models {model} {DBT_CONFIG}',
            dag=self.dag,
        )


    def _prep_tasks(self) -> dict:
        """Returns a dict containing the dbt operators"""
        dbt_tasks = {}
        with TaskGroup(
            group_id='dbt_' + (self.tag +'_' if self.tag else '') + 'group', 
            dag=self.dag, 
            ui_color=self.parent_ui_color
        ) as self.parent_group:
            
            for node in self.nodes:
                child_group = TaskGroup(
                    group_id=node.replace('.snowflake',''), 
                    dag=self.dag, 
                    ui_color=self.child_ui_color
                )

                schema_test = node.replace('model', 'schema_test')
                data_test = node.replace('model', 'data_test')

                dbt_tasks[node] = self._make_dbt_task(node, child_group, 'run')
                dbt_tasks[schema_test] = self._make_dbt_task(node, child_group, 'test')
                dbt_tasks[data_test] = self._make_dbt_task(node, child_group, 'test', '--data')

        return dbt_tasks


    def _filter_nodes(self) -> list:
        """Filter wanted dbt models"""
        return [node for node in self.data['nodes'].keys() 
                if node.split(".")[0] == 'model'
                    and (not self.tag or self.tag in self.data['nodes'][node]['tags'])]