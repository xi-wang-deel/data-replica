import pandas as pd

from datetime import datetime, timezone

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.backends import default_backend

from snowflake.connector import connect
from snowflake.connector.pandas_tools import write_pandas

from ml.contractors_withdrawal_forecast.utils.log.log_utils import get_logger


class SnowflakeDBUtils():
    """
    A Snowflake Operations wrapper, responbile
    for executing Snowflake Python Operations
    """

    def __init__(
        self,
        username: str,
        account: str,
        password: str = None,
        private_key: str = None,
        private_key_path: str = None,
        warehouse: str = "",
        role: str = ""
    ) -> None:

        self.logger = get_logger()

        self.username = username
        self.password = password
        self.private_key = private_key
        self.private_key_path = private_key_path
        self.account = account
        self.warehouse = warehouse
        self.role = role

    def _get_private_key(self) -> bytes:
        """
        Get Snowflake Private Key when needed
        """
        private_key_content = ""

        if self.private_key_path:
            with open(self.private_key_path, "rb") as snowflake_private_key:
                private_key_content = snowflake_private_key.read()
        elif self.private_key:
            private_key_content = self.private_key.encode()
        else:
            raise AttributeError("Snowflake credentials error, invalid private key.")

        private_key = serialization.load_pem_private_key(
            data=private_key_content,
            password=self.password.encode(),
            backend=default_backend()
        )

        return private_key.private_bytes(
            encoding=serialization.Encoding.DER,
            format=serialization.PrivateFormat.PKCS8,
            encryption_algorithm=serialization.NoEncryption()
        )

    def _get_snowflake_connection_params(
        self, extra_params: dict = None
    ) -> dict:
        """
            Get Snwoflake's required connection params

            Args:
                extra_params: A dictionary containing parameters to be added
                              or overwritten from the snowflake connection
                              configuration.

            Returns:
                A dictionary containing snowflake connection
                parameters
        """
        snowflake_connection_params = {
            "user": self.username,
            "account": self.account,
            "warehouse": self.warehouse,
            "role": self.role
        }

        if not self.private_key_path and not self.private_key:
            snowflake_connection_params.update({"password": self.password})
        else:
            snowflake_connection_params.update({"private_key": self._get_private_key()})

        if extra_params:
            snowflake_connection_params.update(extra_params)

        return snowflake_connection_params

    def _lower_column_names(self, df: pd.DataFrame) -> pd.DataFrame:
        """
        Set all Pandas Df columns name to lowercase

        Args:
            df: The input data pandas Dataframe object.

        Returns:
            A column name normalized pandas DataFrame
        """
        df.columns = [column.lower() for column in df.columns]

        return df

    def _upper_column_names(self, df: pd.DataFrame) -> pd.DataFrame:
        """
        Set all Pandas Df columns name to upper

        Args:
            df: The input data pandas Dataframe object.

        Returns:
            A column name normalized pandas DataFrame
        """

        return df.rename(columns=str.upper)

    def query(
        self, query: str, query_params: dict = None, extra_conn_params: dict = {}
    ) -> pd.DataFrame:
        """
        Query data from Snowflake using Pandas API.

        Args:
            query: SQL statement to be executed against snowflake DB
            query_params: Parameters to be added to pandas data reader.
            extra_conn_params: A dict containing parameters to be added
                               to the snowflake connection. E.g. wahrehouse.

        Returns:
            A pandas Dataframe containing the Snowflake query result
        """
        self.logger.info("Reading Data from Snowflake.")
        snowflake_connection_params = self._get_snowflake_connection_params(
            extra_params=extra_conn_params
        )
        with connect(**snowflake_connection_params) as snowflake_conn:
            df_data = pd.read_sql(
                sql=query,
                params=query_params,
                con=snowflake_conn
            )
            df_data = self._lower_column_names(df_data)
        return df_data

    def write(
        self,
        df: pd.DataFrame,
        table_name: str,
        database: str,
        schema: str,
        overwrite: bool = False,
        auto_create_table: bool = True
    ) -> None:
        """
        Write a Pandas Dataframe to Snowflake using the given credentials

        Args:
            df: Dataframe to write to Snowflake.
            table_name: Table name in database.schema to write to.
            database: Database to write to. Default is 'analytics'.
            schema: Schema inside database to write to. Default is 'dbt_machine_learning'.
            overwrite: Overwrite (replace) table if True, else append.
            auto_create_table: Automatically create table if it doesn't exist.
            verbose: Verbosity level, set to 0 to remove any log. Default is 1.

        Returns:
            None
        """
        self.logger.info("Writing Data to Snowflake.")

        df_data = df.copy()
        df_data["saved_at"] = datetime.now(timezone.utc)
        df_data = self._upper_column_names(df_data)

        snowflake_connection_params = self._get_snowflake_connection_params(
            extra_params={
                "database": database,
                "schema": schema
            }
        )
        with connect(**snowflake_connection_params) as snowflake_conn:
            write_pandas(
                conn=snowflake_conn,
                df=df_data,
                table_name=table_name.upper(),
                auto_create_table=auto_create_table,
                overwrite=overwrite,
                database=database.upper(),
                schema=schema.upper()
            )
