from airflow.models.baseoperator import BaseOperator
from deel_custom_packages.hooks.dbt import DbtCoreHook
from deel_custom_packages.exceptions.dbt_execution_error import DbtExecutionError


class DbtCoreOperator(BaseOperator):
    """
        An Operator responsible for handling dbt commands executions,
        this operator abstracts the dbt target paths management as well
        as xcomm outputs and the dbt task lifecycle.

        Args:
            dbt_command (str): A string containing the dbt commands to be executed through the
                               dbt core operator.
    """

    template_fields = ["dbt_command"]

    def __init__(
        self,
        dbt_command: str,
        dbt_target_path: str = None,
        session_variables: dict = None,
        *args,
        **kwargs
    ):
        super().__init__(*args, **kwargs)

        self.dbt_command = dbt_command
        self.session_variables = session_variables
        self.dbt_target_path = dbt_target_path
        self.dbt_core_hook = DbtCoreHook()
        self.return_values = {}

    def __set_xcoms(self, context):
        """
            A private method responsible for setting the values for
            output xcoms based on return values variable.

            Args:
                context (Context): The DBT DAG execution context.
        """

        for key, content in self.return_values.items():

            if content:
                context["ti"].xcom_push(key, content)

    def execute(self, context):
        """
            Operator trigger method, responsible for executing the dbt calls.
        """

        dbt_run_result = self.dbt_core_hook.run_dbt_command(
            dbt_command=self.dbt_command,
            session_variables=self.session_variables,
            dbt_target_path=self.dbt_target_path,
            context=context
        )

        self.return_values = {
            "dbt_invocation_id": dbt_run_result.get("dbt_invocation_id", ""),
            "dbt_tags": dbt_run_result.get("dbt_tags", ""),
            "dbt_commands": dbt_run_result.get("dbt_commands", "")
        }

        self.__set_xcoms(context=context)

        if dbt_run_result.get('return_code', None):
            raise DbtExecutionError(
                "Error on executing dbt command. Check above logs for more details."
            )

        return self.return_values
