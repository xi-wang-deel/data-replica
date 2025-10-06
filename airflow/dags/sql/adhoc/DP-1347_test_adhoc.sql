create or replace table transformation.data_team.test_adhoc
as
select
    'This is a test' as test,
    current_timestamp() as created_at;
