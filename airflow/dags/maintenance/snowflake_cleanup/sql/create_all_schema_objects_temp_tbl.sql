create or replace temp table {analytics_db}.public.all_schema_objects
as 

    select tag_database as database_name,
       tag_schema as schema_name,
       concat_ws('.', tag_database, tag_schema) as schema_full_name
    from snowflake.account_usage.tags
    where deleted is null
    and tag_database in ({clean_up_databases})
    union
    select policy_catalog,
       policy_schema,
       concat_ws('.', policy_catalog, policy_schema) as schema_full_name
    from snowflake.account_usage.masking_policies
    where deleted is null
    and policy_catalog in ({clean_up_databases})   
    union
    select pipe_catalog,
       pipe_schema,
       concat_ws('.', pipe_catalog, pipe_schema) as schema_full_name
    from snowflake.account_usage.pipes
    where deleted is null
    and pipe_catalog in ({clean_up_databases});
