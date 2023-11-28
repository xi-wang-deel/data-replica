--first_contract_type_per_country

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['all_contracts_activity.organization_id', 'fact_contracts.country']) }} as unique_key,
        all_contracts_activity.organization_id,
        int_all_contracts_activation_dates.activated_at,
        fact_contracts.country,
        min(int_all_contracts_activation_dates.activated_at) as first_contract_activated_at,
        min(case
                when int_all_contracts_activation_dates.contract_type_group = 'hris'
                    then int_all_contracts_activation_dates.activated_at end) as hris_first_contract_activated_at,
        min(case
                when int_all_contracts_activation_dates.contract_type_group = 'gp'
                    then int_all_contracts_activation_dates.activated_at end) as gp_first_contract_activated_at,
        min(case
                when int_all_contracts_activation_dates.contract_type_group = 'eor'
                    then int_all_contracts_activation_dates.activated_at end) as eor_first_contract_activated_at,
        min(case
                when int_all_contracts_activation_dates.contract_type_group not in
                    ('hris', 'gp', 'eor')
                    then int_all_contracts_activation_dates.activated_at end) as ic_first_contract_activated_at
    from analytics.dbt_contracts.all_contracts_activity as all_contracts_activity
        join transformation.dbt_contracts.int_all_contracts_activation_dates as int_all_contracts_activation_dates
            on int_all_contracts_activation_dates.contract_oid = all_contracts_activity.contract_oid
        join analytics.dbt_postgres_rds.fact_contracts as fact_contracts
            on all_contracts_activity.contract_id = fact_contracts.contract_id
    group by
        all_contracts_activity.organization_id,
        fact_contracts.country,
        int_all_contracts_activation_dates.activated_at
    qualify row_number() over (
        partition by
            all_contracts_activity.organization_id,
            fact_contracts.country
        order by
            int_all_contracts_activation_dates.activated_at
    ) = 1
)

select * from final