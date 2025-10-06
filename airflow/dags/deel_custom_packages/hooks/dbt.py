import re
import os
import subprocess

from airflow.hooks.base import BaseHook


class DbtCoreHook(BaseHook):
    """
    This is an Airflow hook responsible for handling dbt commands
    execution.
    """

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
            pattern=r"(dbt(?:\s*[-a-zA-Z0-9:_]+\n*)+)", string=command_line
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

        return re.findall(pattern=r"tag:([a-zA-Z0-9_]+)", string=command_line)

    def __get_session_variables(self, session_variables: dict) -> str:
        """
        A python function that returns a list of environment variables
        following the KEY=VALUE standard if they are set to session_variables
        parameter.

        Args:
            session_variables (dict): A dictionary containing the input session variables.

        Returns:
            str: A string containing the session variables set commands. E.g. KEY=VALUE KEY_2=VALUE_2.
        """

        if not session_variables:
            return None

        return " ".join(
            map(lambda item: f"{item[0]}={item[1]}", session_variables.items())
        )

    def run_dbt_command(
        self,
        dbt_command: str,
        dbt_target_path: str = None,
        session_variables: dict = None,
        context=None,
    ):
        """
        Execute the dbt command using the provided input parameters

        Args:
            dbt_command (str): A string containing the dbt command to be executed.
            dbt_target_path (optional<str>): A string containing the path for the dbt target,
                                             if not provided it will assume the default path.
            context: The DAG execution context, when received will be used to compose the
                     dbt target path including the DAG and task id.
                     MUST be passed, otherwise it will add --target None.
        """

        dbt_run_output = {
            "dbt_invocation_id": "",
            "dbt_tags": "",
            "dbt_commands": "",
            "dbt_command_output": "",
            "return_code": "",
            "stderr": "",
        }

        if not dbt_command.lower().startswith("dbt"):
            raise RuntimeError(
                "The command provided to the parameter dbt_command is not a dbt command,"
                " please review it and try again."
            )

        if session_variables:
            session_variables_expression = self.__get_session_variables(
                session_variables=session_variables
            )

            self.log.info(
                "Setting session environment variables before executing the dbt command."
                f" Set Expression: {session_variables_expression}."
            )

            dbt_command = f"{session_variables_expression} {dbt_command}"

        if not dbt_target_path and context:
            dbt_target_path = f'{os.getenv("DBT_TARGET_PATH")}/{context["dag"].dag_id}/{context["ti"].task_id}'

        if dbt_command not in ("dbt debug"):
            dbt_command = f"{dbt_command} --target-path {dbt_target_path}"

        self.log.info(f"Running dbt command {dbt_command}")

        process = subprocess.Popen(
            args=dbt_command, shell=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE
        )

        for stdout_line in iter(process.stdout.readline, b""):
            decoded_line = stdout_line.decode("utf-8").strip()

            dbt_invocation_id = self.__get_dbt_invocation_id(decoded_line)

            if "--output" in dbt_command:
                dbt_run_output["dbt_command_output"] += f"{decoded_line}\n"

            if dbt_invocation_id:
                dbt_run_output["dbt_invocation_id"] = dbt_invocation_id

            self.log.info(decoded_line)

        dbt_run_output["dbt_tags"] = self.__get_dbt_tags(command_line=dbt_command)
        dbt_run_output["dbt_commands"] = self.__get_dbt_commands(
            command_line=dbt_command
        )

        stderr = process.stderr.read().decode("utf-8").strip()
        return_code = process.wait()

        if return_code:
            dbt_run_output["stderr"] = stderr
            dbt_run_output["return_code"] = return_code

            self.log.error(stderr)

        return dbt_run_output
