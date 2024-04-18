from airflow.models.baseoperator import BaseOperator

# from jinja2 import Environment, FileSystemLoader
# import os
from deel_custom_packages.utils.snowflake_utils import snowflake_connection


class CustomSnowflakeOperator(BaseOperator):

    def __init__(self, sql: str, script_type: str, role: str = None, **kwargs):
        super().__init__(**kwargs)

        self.script_type = script_type
        self.query = sql
        self.role = role

    def execute(self, context) -> None:
        if self.script_type == "xcom":
            self.query = context["task"].xcom_pull(context=context, task_ids=self.query)

        # if self.script_type == "file":
        #     cd = os.path.dirname(os.path.abspath(__file__))
        #     template = Environment(
        #         loader=FileSystemLoader(searchpath=cd + "/" + self.query.split("/")[0])
        #     ).get_template(self.query.split("/")[-1])
        #     self.query = context["task"].xcom_pull(context=context, task_ids=self.query)

        if self.query:
            with snowflake_connection() as con:
                if self.role:
                    con.cursor().execute(f"use role {self.role}")
                for qry in self.query.split(";"):
                    print(qry)
                    con.cursor().execute(qry)
