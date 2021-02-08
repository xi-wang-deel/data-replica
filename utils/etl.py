from pyspark.sql import DataFrame
from pyspark.sql import functions as F


class ETL:
    def __init__(self) -> None:
        super().__init__()
    
    def _add_etl_metadata(self, df: DataFrame) -> DataFrame:
        """Adds system columns for auditing ETL tables.

        etl_created_at: Timestamp at which row is first written by ETL process
        etl_updated_at: Timestamp at which row is updated by ETL process. Useful for append/update operations.

        Args:
            df (DataFrame): [description]

        Returns:
            df_out [DataFrame]: [description]
        """
        df_out = df.withColumn("etl_created_at", F.current_timestamp())\
            .withColumn("etl_updated_at", F.current_timestamp())

        return df_out

    def write(self, df: DataFrame, properties: dict, destination_schema: str, destination_table: str, mode: str = "overwrite") -> None:
        host = properties.get("host")
        port = properties.get("port")
        db = properties.get("db")
        url = f"jdbc:postgresql://{host}:{port}/{db}"
        table = f"{destination_schema}.{destination_table}"

        if mode == "overwrite":
            df_etl = self._add_etl_metadata(df=df)
            df_etl.write.jdbc(url=url, table=table, mode=mode,
                          properties=properties)
        else:
            raise Exception(f"Write method {} currently not supported.")
