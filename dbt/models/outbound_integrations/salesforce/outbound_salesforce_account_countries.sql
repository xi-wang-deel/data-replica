-- outbound_salesforce_account_countries.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'account_country_key',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce']
) }}

with account_country as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_id', 'country_name']) }} as account_country_key,
        account_id,
        country_name,
        contract_product_list,
        estimated_employee_count,
        last_2_months_revenue,
        active_contracts,
        {{ dbt_utils.generate_surrogate_key(['contract_product_list',
            'estimated_employee_count','last_2_months_revenue','active_contracts']) }} as property_values_key
    from {{ ref('int_account_country_enriched') }}
    where account_id is not null --remove orgs not linked to any salesforce accounts
    qualify row_number() over (partition by account_id, country_name order by active_contracts desc) = 1

),

salesforce_account_country as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_id', 'country_name']) }} as account_country_key,
        account_country_id as salesforce_account_country_id, --salesforce ID might be null. Used to upsert to salesforce
        account_id,
        country_name,
        product_list,
        estimated_number_of_employees,
        last_2_months_revenue,
        number_of_contracts,
        {{ dbt_utils.generate_surrogate_key(['product_list',
            'estimated_number_of_employees','last_2_months_revenue','number_of_contracts']) }} as property_values_key
    from {{ ref('stg_salesforce_deel__account_country_insights') }}
),

final as (
    select
        ac.account_country_key, --needed for uniqueness
        sac.salesforce_account_country_id, --needed for upsert in Salesforce
        ac.account_id,
        case --fix for encoding in Salesforce
            when ac.country_name = 'Réunion' then 'Reunion'
            when ac.country_name = 'Åland Islands' then 'Aland Islands'
            when ac.country_name = 'Curaçao' then 'Curacao'
            when ac.country_name = 'Saint Barthélemy' then 'Saint Barthelemy'
            else ac.country_name
        end as country_name,
        ac.contract_product_list,
        ac.estimated_employee_count,
        ac.last_2_months_revenue,
        ac.active_contracts,
        current_timestamp as updated_at

    from
        account_country as ac
        left join salesforce_account_country as sac
            on
                ac.account_country_key = sac.account_country_key
    --dont match on property_values_key as its the same data that is in salesforce OR
    --salesforce_account_country_id is null, meaning that the record is not yet created in salesforce
    where ac.property_values_key != sac.property_values_key or sac.salesforce_account_country_id is null
)

select *
from final
qualify row_number() over (partition by account_country_key order by updated_at desc) = 1
