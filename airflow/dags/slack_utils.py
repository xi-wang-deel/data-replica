import os
import requests
from typing import Any, Dict, List, Tuple, Optional

from airflow import DAG
from airflow.hooks.base_hook import BaseHook
from airflow.models.taskinstance import TaskInstance
from airflow.providers.slack.operators.slack_webhook import SlackWebhookOperator

from aws_utils import aws_secret


def send_slack(message: str, context: Optional[Dict[str, Any]] = None):
    
    slack_webhook_token = BaseHook.get_connection('slack_conn').password

    slack_alert = SlackWebhookOperator(
        task_id='slack_message',
        dag=context.get('dag'),
        http_conn_id='slack_conn',
        webhook_token=slack_webhook_token,
        message=message,
        username='airflow'
    )

    return slack_alert.execute(context=context)


def slack_alert(context: Dict[str, Any]):
    
    slack_msg = """
        :poop: The *{dag}* dag failed!
        *Task*: {task}   
        *Execution Time*: {exec_date}  
        :scroll: {log_url} 
    """.format(
        task=context.get('task_instance').task_id.split('.')[-1],
        dag=context.get('task_instance').dag_id,
        ti=context.get('task_instance'),
        exec_date='{0:%Y-%m-%d %H:%M:%S}'.format(context.get('data_interval_start')),
        log_url=f'<{context.get("task_instance").log_url}|*Task logs*>',
    )

    send_slack(slack_msg, context)
    return


def slack_miss_sla(
        dag: DAG,
        task_list: str,
        blocking_task_list: str,
        slas: List[Tuple],
        blocking_tis: List[TaskInstance],
) -> None:
    """Send SLA missed alert to Slack"""

    task_instance: TaskInstance = blocking_tis[0]
    blocking_task_list = blocking_task_list.replace('\n', '\n\t\t')
    slack_msg = f"""
        :clock1: The *{dag.dag_id}* dag missed its SLA!
        *Task*: {task_instance.task_id}
        *Execution Time*: {task_instance.execution_date.strftime("%Y-%m-%d %H:%M:%S")}
        *SLA Time*: {task_instance.task.sla}
        *Task State*: {task_instance.state}
        :scroll: <{task_instance.log_url}|*Task logs*>
    """

    send_slack(slack_msg, {'dag': dag})
    return


def send_slack_file(file_path: str, comment: str=None, channels: str='C02CWS21V5G') -> Any:
    token = aws_secret('SLACK_AIRFLOW_TOKEN')
    endpoint = 'https://slack.com/api/files.upload'

    filename_extension = os.path.basename(file_path)
    filename, extension = os.path.splitext(filename_extension)

    with open(file_path, 'r') as f: content = f.read()

    header = {
        'Authorization': f'Bearer {token}',
        'Content-Type': 'application/x-www-form-urlencoded',
    }

    data = {
        'channels': channels,
        'title': filename,
        'filename': filename_extension,
        'title': filename_extension,
        'initial_comment': comment,
        'content': content,
        'filetype': extension,
    }
    
    return requests.post(endpoint, headers=header, data=data).json()