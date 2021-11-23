from airflow.hooks.base_hook import BaseHook
from airflow.providers.slack.operators.slack_webhook import SlackWebhookOperator


def slack_alert(context):
    slack_webhook_token = BaseHook.get_connection('slack_conn').password
    
    slack_msg = """
        :poop: The *{dag}* dag failed!
        *Task*: {task}   
        *Execution Time*: {exec_date}  
        :scroll: {log_url} 
    """.format(
        task=context.get('task_instance').task_id.split('.')[-1],
        dag=context.get('task_instance').dag_id,
        ti=context.get('task_instance'),
        exec_date='{0:%Y-%m-%d %H:%M:%S}'.format(context.get('execution_date')),
        log_url=f'<{context.get("task_instance").log_url}|*Task logs*>',
    )
    
    failed_alert = SlackWebhookOperator(
        task_id='slack_message',
        http_conn_id='slack_conn',
        webhook_token=slack_webhook_token,
        message=slack_msg,
        username='Airflow'
    )

    return failed_alert.execute(context=context)


def slack_notification(message, context):

    slack_notification = SlackWebhookOperator(
        task_id='slack_notification',
        dag=context.get('dag'),
        http_conn_id='slack_conn',
        webhook_token=BaseHook.get_connection('slack_conn').password,
        message=message,
        username='Airflow',
    )
    return slack_notification.execute(context=context)