**Read Front Api DAG**

This dag fetches the data for front from API with following params

1. date_from : date from where to start the data ingestion
2. date_to : date where to end the data ingestion
3. wait_time_seconds : wait till the report gets ready in front server
4. max_api_retry : hitting the api over and over again till the report is ready. If hit the max point then dag won't wait and fail
