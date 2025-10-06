# Looker History query DAG

The Looker History Query DAG is designed to fetch daily data from the `system__activity` model in Looker. Moreover, it can be easily extended to provide a more generic solution for running any Looker inline query.


### Running The DAG manually

Simply, trigger the run with the bellow config:

`{
    "query_filter": "2023-09-01 02:30 to 2024-02-08 02:30"
}`

The provided query_filter parameter is crucial for filtering the date range. You can use any valid [Looker filter expression](https://cloud.google.com/looker/docs/filter-expressions) to specify the desired time period.
