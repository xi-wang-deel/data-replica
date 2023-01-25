from pyspark.sql import DataFrame
from pyspark.sql import functions as F
import warnings


class ETL:
    def __init__(self) -> None:
        super().__init__()

    def _add_extract_metadata(self, df: DataFrame) -> DataFrame:
        """Adds system columns for auditing ETL tables.

        etl_extracted_at: Timestamp at which row is first extracted by ETL process

        Args:
            df (DataFrame): [description]

        Returns:
            df_out [DataFrame]: [description]
        """
        df_out = df.withColumn("etl_extracted_at", F.current_timestamp())

        return df_out

    def _add_partition_col(self, df: DataFrame, source_col: str, partition_col: str):
        """Adds the column for partitions on Spark write. The column must be based on an existing
        column value, known as source_col_name. This is because when a partitioned write is conducted,
        the partition column is not kept in the written table.

        Args:
            df (DataFrame): [description]
            source_col: The column to duplicate to create column for partitioning.
            partition_col (str): [description]

        Example: source_col = 'day' & partition_col = 'dt'
        """
        df_out = df.withColumn(partition_col, df[source_col])

        return df_out

    def write_to_db(
        self,
        df: DataFrame,
        credentials: dict,
        destination_schema: str,
        destination_table: str,
        mode: str = "overwrite",
    ):
        host = credentials.get("host")
        port = credentials.get("port")
        db = credentials.get("db")
        url = f"jdbc:postgresql://{host}:{port}/{db}"
        table = f"{destination_schema}.{destination_table}"
        properties = {
            "user": credentials.get("username"),
            "password": credentials.get("password"),
            "driver": "org.postgresql.Driver",
        }

        if mode == "overwrite":
            warnings.warn(
                f"All data for {destination_schema}.{destination_table} will be"
                " overwritten"
            )

            df_etl = self._add_extract_metadata(df=df)
            df_etl.write.jdbc(url=url, table=table, mode=mode, properties=properties)
        elif mode == "append":
            warnings.warn(
                f"Data is being appended to {destination_schema}.{destination_table},"
                " data may be duplicated"
            )

            df_etl = self._add_extract_metadata(df=df)
            df_etl.write.jdbc(url=url, table=table, mode=mode, properties=properties)
        else:
            raise Exception(
                f"Write method {mode} is currently not supported for DB writes."
            )

    def write_to_s3(
        self,
        df: DataFrame,
        destination_table: str,
        partition_params: dict = None,
        mode: str = "upsert",
    ):
        if mode in ["overwrite", "upsert"]:
            source_col = partition_params.get("source_col")
            partition_col = partition_params.get("partition_col")

            df_etl = self._add_extract_metadata(df=df)
            df_etl = self._add_partition_col(
                df=df_etl, source_col=source_col, partition_col=partition_col
            )

            df_etl.repartition(partition_col).write.format("parquet").mode(
                "overwrite"
            ).partitionBy(partition_col).save(
                f"s3://deel-data/etl/tables/{destination_table}"
            )

        else:
            raise Exception(f"Write method {mode} currently not supported.")

    # TODO: remove this method, it is old
    def write(
        self,
        df: DataFrame,
        credentials: dict,
        destination_schema: str,
        destination_table: str,
        mode: str = "overwrite",
        partition_params: dict = None,
    ) -> None:
        host = credentials.get("host")
        port = credentials.get("port")
        db = credentials.get("db")
        url = f"jdbc:postgresql://{host}:{port}/{db}"
        table = f"{destination_schema}.{destination_table}"
        properties = {
            "user": credentials.get("username"),
            "password": credentials.get("password"),
            "driver": "org.postgresql.Driver",
        }

        if mode == "overwrite" or mode == "append":
            df_etl = self._add_extract_metadata(df=df)
            df_etl.write.jdbc(url=url, table=table, mode=mode, properties=properties)

        elif mode == "upsert":
            source_col = partition_params.get("source_col")
            partition_col = partition_params.get("partition_col")

            df_etl = self._add_partition_col(
                df=df, source_col=source_col, partition_col=partition_col
            )
            df_etl.repartition(partition_col).write.format("parquet").mode(
                "overwrite"
            ).partitionBy(partition_col).save(
                f"s3://deel-data/etl/tables/{destination_table}"
            )

        else:
            raise Exception(f"Write method {mode} currently not supported.")
