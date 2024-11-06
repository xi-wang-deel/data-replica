from airflow.models import Variable
from airflow.plugins_manager import AirflowPlugin
from airflow.exceptions import AirflowException


def setup_sentry():
    try:
        import sentry_sdk
    except ImportError as e:
        raise AirflowException("sentry_sdk is not installed: {}".format(str(e)))

    sentry_dsn = Variable.get("sentry_dsn", None)
    environment = Variable.get("airflow_env", "dev")

    sentry_sdk.init(
        dsn=sentry_dsn,
        environment=environment,
        traces_sample_rate=1.0
    )


class SentryPlugin(AirflowPlugin):
    name = "sentry_plugin"

    def on_load(self, *args, **kwargs):
        setup_sentry()
