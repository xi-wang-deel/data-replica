import re
import subprocess

from airflow.models.baseoperator import BaseOperator


class CustomBashOperator(BaseOperator):

    """
        A custom dbt operator, which is an abstraction of
        Airflow Bashcommand Operator.
    """

    template_fields = ["bash_command"]

    def __init__(self, bash_command: str, **kwargs):
        super().__init__(**kwargs)

        self.bash_command = bash_command
        self.return_values = {}

    def __get_dbt_invocation_id(self, log: str) -> list[str]:
        """
            A private function that returns the DBT invocation ID
            expecting the following pattern: {"invocation_id": ""}

            Args:
                log (str): A log record to search for dbt invocation id.

            Returns:
                (list[str]): A list of strings containing the found dbt invocation_ids
        """

        dbt_invocation_id_expression = r'{"invocation_id":\s*"([a-f0-9\-]+)"}'

        invocation_ids = re.findall(dbt_invocation_id_expression, log)

        if len(invocation_ids) > 0:
            return invocation_ids[0]

        return []

    def execute(self, context):
        """
            Executed a dbt commands in a bash standard using Python
            subprocess

            Returns:
                (str): Returns the dbt invocation ID
        """

        self.log.info(f"Running bash command: {self.bash_command.split(' ')}")

        process = subprocess.Popen(
            args=self.bash_command,
            shell=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE
        )

        for stdout_line in iter(process.stdout.readline, b''):
            decoded_line = stdout_line.decode('utf-8').strip()

            dbt_invocation_id = self.__get_dbt_invocation_id(decoded_line)

            if dbt_invocation_id:
                self.return_values["dbt_invocation_id"] = dbt_invocation_id

            self.log.info(decoded_line)

        stderr = process.stderr.read().decode('utf-8').strip()
        return_code = process.wait()

        if self.return_values.get("dbt_invocation_id", None):
            context["ti"].xcom_push("dbt_invocation_id", self.return_values.get("dbt_invocation_id"))

        if return_code != 0:
            raise Exception(f"The command can't be executed successfully. Error: {stderr or 'Check details above.'}")

        return self.return_values
