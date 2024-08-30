-- rpt_sales_audit_flow_arr.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['pd.uid', 'pd.topic', 'pd.request_created_at', 'pd.organization_id']) }} as unique_key,
        pd.uid,
        pd.topic,
        pd.request_created_at,
        pd.adjustment_type,
        pd.organization_id,
        do.account_id,
        coalesce(do.account_name, do.name) as company_name,
        pd.credited_owner_email,
        om.user_id as credited_owner_id,
        om.crediting_role,
        pd.credited_arr,
        pd.credited_arr / 12 as credited_mrr,
        -- the following will be null for overwrites
        pd.crediting_value_rule,
        case
            when pd.crediting_value_rule like 'eor%' then 'eor'
            when pd.crediting_value_rule like 'gp_%' then 'gp'
            when pd.crediting_value_rule like any ('contractor%', 'premium') then 'contractor'
            when pd.crediting_value_rule like 'shield_%' then 'shield'
            else 'organization'
        end as contract_category,
        to_date('2024-08-31') as credit_at,
        '2024-08' as crediting_month,
        case
            when pd.crediting_status = 'new' then 'New'
            when pd.crediting_status = 'expansion' then 'Expansion'
        end as crediting_status,
        coalesce((ad.ae_territory_designation is null or ad.ae_territory_designation = 'Primary Territory'), false) as is_primary_territory,
        om.owner_manager_sfdc as credited_owner_manager,
        om.owner_name as credited_owner_name,
        true as is_audit_override
    from {{ ref('int_my_sales_audit_requests') }} as pd

        left join {{ ref('dim_organization') }} as do
            on pd.organization_id = do.organization_id

        left join {{ ref('rpt_account_attribution_daily') }} as ad
            on
                do.account_id = ad.account_id
                and credit_at = ad.date

        left join {{ ref('rpt_credit_owner_meta_daily') }} as om
            on
                pd.credited_owner_email = om.owner_email
                and credit_at = om.partition_date
    where pd.topic = 'ARR'
)

select * from final
