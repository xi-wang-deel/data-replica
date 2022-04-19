{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "sales",
    tags = ["salesforce"]
) }}

with payment_methods as (
    select
        o.organization_id,
        nullif(least(ifnull(min(p1.created_at),'12/31/9000'), ifnull(min(p2.created_at),'12/31/9000'), ifnull(min(p3.created_at),'12/31/9000')),'12/31/9000') as first_payment_method_created_at
    from
        {{ ref('dim_organization') }} as o
        left join {{ ref('dim_team') }} as t
            on t.organization_id = o.organization_id
        left join {{ ref('fact_invoices') }} as i
            on i.team_id = t.team_id
        left join {{ ref('fact_contracts') }} as c
            on c.team_id = t.team_id
        left join {{ ref('payment_method_snapshot') }} as p1
            on i.client_profile_id = p1.profile_id
        left join {{ ref('payment_method_snapshot') }} as p2
            on c.client_profile_id = p2.profile_id
        left join {{ ref('dim_profile') }} as cl
            on cl.last_organization_id = o.organization_id
            and cl.profile_type = 'client'
        left join {{ ref('payment_method_snapshot') }} as p3
            on cl.profile_id = p3.profile_id
    group by 1
),

org_onboarding_info as (
    select
        o.account_id,
        o.name as organization_name,
        o.created_date as org_created_at,
        o.first_payment_date,
        cl.name as client_name,
        cl.email as client_email,
        pm.first_payment_method_created_at,
        c.client_profile_id,
        case when c.contract_type = 'eor' then 'EOR contracts' else 'Other contracts' end as contract_type,
        sum(iff(c.created_at is not null, 1, 0)) as ct_contracts,
        sum(iff(c.client_signed_at is not null, 1, 0)) as ct_client_signed,
        sum(iff(c.contractor_signed_at is not null, 1, 0)) as ct_contractor_signed,
        sum(iff(eor.first_deposit_paid_at is not null, 1, 0)) as ct_deposits_paid,
        sum(iff(c.first_payment_at is not null, 1, 0)) as ct_first_payment_made
    from
        {{ ref('fact_contracts') }} as c
        left join {{ ref('dim_organization') }} as o
            on o.organization_id = c.organization_id
        left join payment_methods pm
            on pm.organization_id = c.organization_id
        left join {{ ref('dim_profile') }} as cl
            on cl.profile_id = c.client_profile_id
            and cl.profile_type = 'client'
        left join {{ ref('fact_eor_contracts') }} as eor
            on eor.contract_id = c.contract_id
    where c.contract_type not in ('employee', 'commission')
        and c.client_profile_id is not null
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9
),

prod_data_joined as (
    select
        account_id,
        organization_name,
        client_name,
        client_email,
        client_profile_id,
        contract_type,
        first_payment_date,
        date_trunc(day, org_created_at)::date as org_created_at,
        iff(first_payment_method_created_at is not null, true, false) as is_payment_method_created,
        ct_contracts as ct_contracts_created,
        ct_client_signed as ct_contracts_signed_by_client,
        ct_contractor_signed as ct_contracts_signed_by_contractor,
        case
            when contract_type = 'EOR contracts'
                then ct_deposits_paid::string
            else 'not EOR'::string
        end as ct_deposits_paid,
        ct_first_payment_made
    from
        org_onboarding_info
    order by organization_name asc, client_name asc, contract_type asc
),

opportunities as (
    select
        sm.opportunity_name,
        sm.opportunity_created_date,
        sm.account_id,
        su.user_name,
        sm.stage_name
    from
        {{ ref('salesforce_model') }} as sm
        left join {{ ref('dim_salesforce_user') }} as su
            on sm.opportunity_owner_id = su.user_id
    where
        sm.stage_name in ('Onboarding', 'Closed Won')
        qualify row_number() over (partition by sm.account_id order by sm.opportunity_created_date) = 1
)

select
    ops.opportunity_name,
    ops.user_name as opportunity_owner,
    ops.stage_name,
    iff(pr.account_id is null,false,true) as is_organization_created,
    pr.organization_name,
    pr.client_name,
    pr.client_email,
    pr.client_profile_id,
    pr.contract_type,
    pr.org_created_at,
    pr.is_payment_method_created,
    pr.ct_contracts_created,
    pr.ct_contracts_signed_by_client,
    pr.ct_contracts_signed_by_contractor,
    pr.ct_deposits_paid,
    pr.ct_first_payment_made
from
    opportunities as ops
    left join prod_data_joined as pr
        on ops.account_id = pr.account_id
where
    (pr.first_payment_date > current_date - interval '4 months' or pr.first_payment_date is null)
        and ops.opportunity_created_date > '2021-05-31'