from pyspark.sql import DataFrame

class ETL:
    def __init__(self) -> None:
        super().__init__()

    def _upsert():
        pass 

    def _add_etl_metadata(df: DataFrame):
        return df.withColumn(
            "__"
        )

    def write(df: DataFrame, properties: dict, destination_schema: str, destination_table: str, mode: str = "overwrite"):
        host = properties.get("host")
        port = properties.get("port")
        db = properties.get("db")
        url = f"jdbc:postgresql://{host}:{port}/{db}"
        table = f"{destination_schema}.{destination_table}"

        if mode == "overwrite":
            df.write.jdbc(url=url, table=table, mode=mode, properties=properties)
        else:
            raise Exception(f"Write method {} currently not supported.")
        
