import json
import pickle
from collections import namedtuple
from collections.abc import Iterable
from typing import Optional, List, Tuple, Union

from airflow import DAG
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
    
    :param tag: one or more dbt tags.
    :type tag: string or list[str].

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
        dag: Optional[DAG] = None, 
        tag: Optional[Union[str, Iterable]] = None,
        **kwargs
    ):
        super().__init__()
        self.dag = dag or DagContext.get_current_dag()
        self.tag = tag if isinstance(tag, Iterable) and type(tag) != str else tag.split()
        self.kwargs = kwargs

        self.data = get_manifest()
        self.nodes = self._filter_nodes()
        self.test_models = self._get_test_models()
        self.dbt_tasks = self._prep_tasks()
        
    
    def __call__(self, upstream: Union[BaseOperator, dict]=None, downstream: BaseOperator=None) -> None:
        return self.map_tasks(upstream, downstream)


    def map_tasks(self, upstream: Union[BaseOperator, dict]=None, downstream: BaseOperator=None) -> None:
        """
        Creates all of the DAG's mappings

        :param upstream: upstream tasks to the dbt models.
        :type dag: Airflow Task or a dict(dbt_tag: task). 
            This param also takes a list of upstream tasks for a given dbt tag -> dict(dbt_tag: [tasks]).

        :param downstream: downstream task to the dbt models.
        :type dag: Airflow Task.
        """

        if downstream: dependencies = set()
        node_names = set(n.name for n in self.nodes)

        for node in self.nodes:
            # Set dependency to run tests
            obj_type = node.name.split('.')[0]
            
            if node.name.split('.')[-1] in self.test_models:
                test = node.name.replace(obj_type, 'test')
                self.dbt_tasks[node.name] >> self.dbt_tasks[test]
            
            # Set all model -> model dependencies
            upstream_nodes = self.data['nodes'][node.name]['depends_on']['nodes']

            for upstream_node in upstream_nodes:
                if upstream_node.split('.')[0] in self.wanted_objects and upstream_node in node_names:
                    
                    upstream_type = upstream_node.split('.')[0]
                    upstream_test = upstream_node.replace(upstream_type, 'test')
                    (self.dbt_tasks[upstream_test] if upstream_node.split('.')[-1] in self.test_models else self.dbt_tasks[upstream_node]) >> self.dbt_tasks[node.name]

                    if downstream: dependencies.add(upstream_node)

            # Set upstream nodes
            if upstream and not [up for up in upstream_nodes if up in node_names]:
                if type(upstream) != dict:
                    upstream >> self.dbt_tasks[node.name]
                elif isinstance(upstream.get(node.tag), Iterable):
                    [up >> self.dbt_tasks[node.name] for up in upstream.get(node.tag)]                      
                else: 
                    upstream.get(node.tag) >> self.dbt_tasks[node.name]

        # Set downstream nodes
        if downstream:
            for node in self.nodes:
                if node.name not in dependencies:
                    self.dbt_tasks[node.name] >> downstream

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
            group_id='dbt_' + ('-'.join(self.tag) +'_' if self.tag else '') + 'group', 
            dag=self.dag, 
            ui_color=self.parent_ui_color
        ) as self.parent_group:
            
            for node in self.nodes:

                obj_type = node.name.split('.')[0] # wanted_objects
                self.child_group = None

                if node.name.split('.')[-1] in self.test_models:
                    self.child_group = TaskGroup(
                        group_id=node.name.split('.')[-1], 
                        dag=self.dag, 
                        ui_color=self.child_ui_color
                    )
                    test = node.name.replace(obj_type, 'test')
                    dbt_tasks[test] = self._make_dbt_task(node.name, obj_type, 'test -m')
                
                cmd = self.dbt_commands.get(obj_type)       
                dbt_tasks[node.name] = self._make_dbt_task(node.name, obj_type, cmd)

        return dbt_tasks


    def _filter_nodes(self) -> List[Tuple[str, str]]:
        """Filter wanted dbt objects based on the tags"""
        nodes = namedtuple('nodes', 'name tag')
        wanted_nodes = []

        for node in self.data['nodes'].keys():
            if node.split(".")[0] in self.wanted_objects:
                if not self.tag:
                    wanted_nodes.append(nodes(node, ''))
                else:
                    [wanted_nodes.append(nodes(node, tag)) for tag in self.tag 
                        if tag in self.data['nodes'][node]['tags']] 

        return wanted_nodes


    def _get_test_models(self) -> set:
        """Get models with tests from pickle file"""
        file_name = DBT_HOME + '/models_to_test.pickle'
        with open(file_name, "rb") as f:
            models = pickle.load(f)

        return models