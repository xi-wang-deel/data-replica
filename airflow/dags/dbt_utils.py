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
    wanted_objects = set(['model', 'snapshot'])
    dbt_commands = {
        'model': 'run -m',
        'snapshot': 'snapshot -s',
    }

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
            # Set dependency to run tests
            test = node.replace(self.obj_type, 'test')
            self.dbt_tasks[node] >> self.dbt_tasks[test]
            
            # Set all model -> model dependencies
            upstream_nodes = self.data['nodes'][node]['depends_on']['nodes']

            for upstream_node in upstream_nodes:
                if upstream_node.split('.')[0] in self.wanted_objects and upstream_node in self.nodes:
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


    def _make_dbt_task(self, node: str, dbt_cmd: str) -> BashOperator:
        """Returns an Airflow operator either run and test an individual object"""
        obj_name = node.split('.')[-1]
        if 'test' in dbt_cmd: node = node.replace(self.obj_type, 'test')

        return BashOperator(
            task_id=node.replace('.snowflake',''),
            task_group=self.child_group,
            bash_command=f'dbt {dbt_cmd} {obj_name} {DBT_CONFIG}',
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
                self.child_group = TaskGroup(
                    group_id=node.replace('.snowflake',''), 
                    dag=self.dag, 
                    ui_color=self.child_ui_color
                )

                self.obj_type = node.split('.')[0] # wanted_objects
                cmd = self.dbt_commands.get(self.obj_type)
                test = node.replace(self.obj_type, 'test')

                dbt_tasks[node] = self._make_dbt_task(node, cmd)
                dbt_tasks[test] = self._make_dbt_task(node, 'test -m')

        return dbt_tasks


    def _filter_nodes(self) -> set:
        """Filter wanted dbt objects"""
        return set(node for node in self.data['nodes'].keys() 
                if node.split(".")[0] in self.wanted_objects
                    and (not self.tag or self.tag in self.data['nodes'][node]['tags']))