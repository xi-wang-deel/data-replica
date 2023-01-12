import logging
import os

from airflow.models import Variable
from airflow.models.baseoperator import BaseOperator

from snowflake_utils import get_table_column_names
from aws_utils import S3Interface, aws_secret, prep_copy_file
from airflow_utils import make_request, write_dict_csv


class SimplesatApiOperator(BaseOperator):
    def __init__(self, task_num, **kwargs):
        super().__init__(**kwargs)
        self.task_num = task_num
        self.SIMPLESET_WORKERS = int(Variable.get("SIMPLESET_WORKERS", "10"))
        self.SIMPLESAT_TOKEN = aws_secret("SIMPLESAT_TOKEN")

        self.base_url = (
            "https://api.simplesat.io/api/answers?page={page}&page_size=1000"
        )

    def execute(self, context):
        self.missing_cols = []
        task_num = self.task_num
        data = self.get_data()
        csv_files = [write_dict_csv(f"SIMPLESAT_API_DATA_{task_num}.csv", data)]
        if self.missing_cols:
            logging.warning(
                "******** Ignoring this list of new columns : ********\n{}".format(
                    "\n".join(self.missing_cols)
                )
            )
        # Save and load into Snowflake
        s3 = S3Interface()
        sql_command = prep_copy_file(s3, csv_files, "simplesat", do_truncate=False)
        return sql_command.replace(
            f".SIMPLESAT_API_DATA_{task_num}", ".SIMPLESAT_API_DATA"
        )

    def flatten_data(self, y):
        out = {}

        def flatten(x, name=""):
            if type(x) is dict:
                for a in x:
                    flatten(x[a], name + a + "_")
            elif type(x) is list:
                i = 0
                for a in x:
                    flatten(a, name + str(i) + "_")
                    i += 1
            else:
                out[name[:-1]] = x

        flatten(y)
        return out

    def get_data(self):

        headers = {"X-Simplesat-Token": self.SIMPLESAT_TOKEN}

        page_num = self.task_num
        results = make_request(
            self.base_url.format(page=page_num), headers=headers
        ).json()

        data_list = results.get("answers")
        cnt = 2
        while 1 == 1:
            logging.info("URL -> " + self.base_url.format(page=page_num))
            logging.info("getting Page " + str(cnt))

            try:
                page_num = page_num + self.SIMPLESET_WORKERS
                results = make_request(
                    self.base_url.format(page=page_num), headers=headers
                ).json()

                if "detail" in results:
                    break
                if not results.get("answers") and "detail" not in results:
                    continue
                data_list = data_list + results.get("answers")
                cnt += 1
                if results.get("next") == "null":
                    break
            except:  # noqa: E722
                break

        if data_list:
            # data_list = data_list
            logging.info("Normalizing Json ")
            logging.info(len(data_list))
            logging.info("Normalizing Json ")
            final_rsl = []
            column_list = []
            for data in data_list:
                flat_data = self.flatten_data(data)
                final_rsl.append(flat_data)
                for k in flat_data.keys():
                    if k not in column_list:
                        column_list.append(k)
            logging.info(final_rsl)

            logging.info("Normalizing Json ")
            logging.info(column_list)

            self.existing_columns = get_table_column_names(
                os.getenv("SNOWFLAKE_RAW_DB"), "api", "SIMPLESAT_API_DATA"
            )
            if self.existing_columns:
                missing_cols = [
                    col
                    for col in column_list
                    if col.upper() not in self.existing_columns
                ]
                for data in final_rsl:
                    [data.pop(col) if col in data else data for col in missing_cols]
                [column_list.remove(col) for col in missing_cols]
                self.missing_cols = missing_cols

            return {"headers": column_list, "rows": final_rsl}
