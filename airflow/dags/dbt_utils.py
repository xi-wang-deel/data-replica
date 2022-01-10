import json
import pickle
from typing import Optional
from airflow.models import Variable
from airflow.models.dag import DagContext
from airflow.utils.task_group import TaskGroup
from airflow.operators.bash import BashOperator
from airflow.models.taskmixin import TaskMixin
from airflow.models.baseoperator import BaseOperator

DBT_HOME = Variable.get('dbt_home')
DBT_CONFIG = f'--profiles-dir {DBT_HOME} --project-dir {DBT_HOME}'


def get_manifest():
    """
    Get manifest json
    """
    manifest_path = DBT_HOME + '/target/manifest.json'
    with open(manifest_path) as manifest_file:
        data = json.load(manifest_file)
        
    return data


class DbtTaskGenerator(TaskMixin):
    """
    A Task that uses the dbt manifest.json file to map all the task dependencies.
    
    :param dag: a parent Airflow DAG where the dbt taks belong.
    :type dag: Airflow DAG.
    
    :param tag: a dbt tag.
    :type tag: string.

    :param execution_timeout: time for the execution to timeout.
    :type execution_timeout: time_delta.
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
        super().__init__()
        self.dag = dag or DagContext.get_current_dag()
        self.tag = tag
        self.kwargs = kwargs

        self.data = get_manifest()
        self.nodes = self._filter_nodes()
        self.test_models = self._get_test_models()
        self.dbt_tasks = self._prep_tasks()
        
    
    def __call__(self):
        return self.map_tasks


    def map_tasks(self, upstream: BaseOperator=None, downstream: BaseOperator=None) -> None:
        """Creates all of the DAG's mappings"""
        if downstream: dependencies = set()
        if upstream: self.nodes = set(self.nodes)

        for node in self.nodes:
            # Set dependency to run tests
            obj_type = node.split('.')[0]
            
            if node.split('.')[-1] in self.test_models:
                test = node.replace(obj_type, 'test')
                self.dbt_tasks[node] >> self.dbt_tasks[test]
            
            # Set all model -> model dependencies
            upstream_nodes = self.data['nodes'][node]['depends_on']['nodes']

            for upstream_node in upstream_nodes:
                if upstream_node.split('.')[0] in self.wanted_objects and upstream_node in self.nodes:
                    
                    upstream_type = upstream_node.split('.')[0]
                    upstream_test = upstream_node.replace(upstream_type, 'test')
                    (self.dbt_tasks[upstream_test] if upstream_node.split('.')[-1] in self.test_models else self.dbt_tasks[upstream_node]) >> self.dbt_tasks[node]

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


    def _make_dbt_task(self, node: str, obj_type: str, dbt_cmd: str) -> BashOperator:
        """Returns an Airflow operator either run and test an individual object"""
        obj_name = node.split('.')[-1]
        if 'test' in dbt_cmd: node = node.replace(obj_type, 'test')

        return BashOperator(
            task_id=node.replace('.snowflake',''),
            task_group=self.child_group,
            bash_command=f'dbt --use-experimental-parser --no-write-json {dbt_cmd} {obj_name} {DBT_CONFIG}',
            dag=self.dag,
            execution_timeout=self.kwargs.get('execution_timeout'),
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

                obj_type = node.split('.')[0] # wanted_objects
                self.child_group = None

                if node.split('.')[-1] in self.test_models:
                    self.child_group = TaskGroup(
                        group_id=node.split('.')[-1], 
                        dag=self.dag, 
                        ui_color=self.child_ui_color
                    )
                    test = node.replace(obj_type, 'test')
                    dbt_tasks[test] = self._make_dbt_task(node, obj_type, 'test -m')
                
                cmd = self.dbt_commands.get(obj_type)       
                dbt_tasks[node] = self._make_dbt_task(node, obj_type, cmd)

        return dbt_tasks


    def _filter_nodes(self) -> list:
        """Filter wanted dbt objects"""
        return [node for node in self.data['nodes'].keys() 
                if node.split(".")[0] in self.wanted_objects
                    and (not self.tag or self.tag in self.data['nodes'][node]['tags'])]


    def _get_test_models(self) -> set:
        """Get models with tests from pickle file"""
        file_name = DBT_HOME + '/models_to_test.pickle'
        with open(file_name, "rb") as f:
            models = pickle.load(f)

        return models