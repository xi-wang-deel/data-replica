import os
import re
import subprocess

from airflow.models.baseoperator import BaseOperator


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

    def __init__(self, dbt_command: str, dbt_target_path: str = None, *args, **kwargs):
        super().__init__(*args, **kwargs)

        self.dbt_command = dbt_command
        self.dbt_target_path = dbt_target_path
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

    def __get_dbt_commands(self, command_line: str):
        """
            Get dbt commands from Airflow DAGs source code.

            Args:
            command_line (str): The command line to extract the dbt command.

            return:
                list: A list of strings containing dbt commands within DAG's source code
        """
        dbt_commands = re.findall(
            pattern=r'(dbt(?:\s*[-a-zA-Z0-9:_]+\n*)+)',
            string=command_line
        )

        return [dbt_command for dbt_command in dbt_commands if "-s" in dbt_command]

    def __get_dbt_tags(self, command_line: str):
        """
            Get dbt tags from a given dbt command

            Args:
            command_line (str):  The command line to extract the dbt tags..

            return:
                list: A list of strings containing dbt commands within DAG's source code
        """
        if not command_line:
            return None

        return re.findall(pattern=r'tag:([a-zA-Z0-9_]+)', string=command_line)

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

        if not self.dbt_command.lower().startswith("dbt"):
            raise RuntimeError(
                "The command provided to the parameter dbt_command is not a dbt command,"
                " please review it and try again."
            )

        if not self.dbt_target_path:
            self.dbt_target_path = f'{os.getenv("DBT_TARGET_PATH")}/{context["dag"].dag_id}'

        self.dbt_command = f"{self.dbt_command} --target-path {self.dbt_target_path}"

        self.log.info(f"Running dbt command {self.dbt_command}")

        process = subprocess.Popen(
            args=self.dbt_command,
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

        self.return_values["dbt_tags"] = self.__get_dbt_tags(command_line=self.dbt_command)
        self.return_values["dbt_commands"] = self.__get_dbt_commands(command_line=self.dbt_command)

        stderr = process.stderr.read().decode('utf-8').strip()
        return_code = process.wait()

        self.__set_xcoms(context=context)

        if return_code != 0:
            raise Exception(
                "The dbt command can't be executed successfully."
                f" Error: {stderr or 'Check details above.'}"
            )

        return self.return_values
