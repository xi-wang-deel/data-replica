-- int_profile_features_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['core', 'product_data_hub'],
    enabled = false,
  )
}}

-- ideal schema > unique_key | date | organization_id | profile_id | feature_category | feature_name | metric_name | metric_result
-- all metric_results represented as integers

with daily_profile_spine as ( -- import date / profile_id values for date spine
    select
        iac.date::date as date,
        iac.worker_profile_id as profile_id,
        iac.organization_id,
        iac.contract_type_main
    from {{ ref('int_contract_activity_daily') }} as iac
    where
        iac.worker_profile_id is not null
        and iac.organization_id is not null
    group by all
),

ic_profiles_w_ongoing_advances as (
    select
        a.approved_at::date as start_date,
        coalesce(a.settled_at, a.due_date)::date as end_date,
        a.contractor_id as profile_id,
        c.organization_id
    from {{ ref('int_deel_advances') }} as a
        inner join {{ ref('int_contracts') }} as c
            on a.contract_id = c.contract_id
    where a.approved_at is not null
),

daily_ic_profiles_w_ongoing_advances as (
    select
        spine.date,
        spine.profile_id,
        spine.organization_id,
        'fintech' as feature_category,
        'deel_advance' as feature_name,
        'count_ic_profiles_w_ongoing_approved_advance' as metric_name,
        1 as metric_result
    from daily_profile_spine as spine
        inner join ic_profiles_w_ongoing_advances as ipwoa
            on
                spine.date between ipwoa.start_date and ipwoa.end_date
                and spine.profile_id = ipwoa.profile_id
                and spine.organization_id = ipwoa.organization_id
                and spine.contract_type_main = 'ic'
    group by all
),

ic_profiles_w_approved_pos_tx_card_transactions as (
    select
        t.transaction_at::date as start_date,
        dateadd('day', 30, t.transaction_at)::date as end_date, -- measuring occurrence as instance in time
        t.contractor_id as profile_id,
        c.organization_id
    from {{ ref('int_deel_card_transactions') }} as t
        inner join {{ ref('int_contracts') }} as c
            on
                t.contractor_id = c.worker_profile_id
                and t.transaction_at between c.start_date and coalesce(c.end_date, c.expected_end_date, current_date)
    where
        t.type = 'pos_tx'
        and t.status = 'approved'
        and c.organization_id is not null
),

daily_ic_profiles_w_approved_pos_tx_card_transactions as (
    select
        spine.date,
        spine.profile_id,
        spine.organization_id,
        'fintech' as feature_category,
        'deel_card' as feature_name,
        'count_ic_profiles_w_approved_pos_tx_transaction' as metric_name,
        1 as metric_result
    from daily_profile_spine as spine
        inner join ic_profiles_w_approved_pos_tx_card_transactions as ipwat
            on
                spine.date between ipwat.start_date and ipwat.end_date
                and spine.profile_id = ipwat.profile_id
                and spine.organization_id = ipwat.organization_id
                and spine.contract_type_main = 'ic'
    group by all
),

ic_profiles_used_early_withdrawal as (
    select
        i.money_received_at::date as start_date,
        dateadd('day', 30, i.money_received_at)::date as end_date, -- measuring occurrence as instance in time
        i.contractor_profile_id as profile_id,
        c.organization_id
    from {{ ref('stg_deel_public__invoice') }} as i
        inner join {{ ref('int_contracts') }} as c
            on i.contract_id = c.contract_id
    where
        i.is_early_paid = true
        and i.status = 'paid'
    group by all
),

daily_ic_profiles_used_early_withdrawal as (
    select
        spine.date,
        spine.profile_id,
        spine.organization_id,
        'fintech' as feature_category,
        'early_withdrawals' as feature_name,
        'count_ic_profiles_used_early_withdrawal' as metric_name,
        1 as metric_result
    from daily_profile_spine as spine
        inner join ic_profiles_used_early_withdrawal as ipuew
            on
                spine.date between ipuew.start_date and ipuew.end_date
                and spine.profile_id = ipuew.profile_id
                and spine.organization_id = ipuew.organization_id
                and spine.contract_type_main = 'ic'
    group by all
),


profiles_w_documents_engagement as (

    select
        de.last_engagement_date::date as start_date,
        dateadd('day', 180, de.last_engagement_date)::date as end_date, -- measuring occurrence as instance in time
        de.profile_id as profile_id,
        c.organization_id

    from
        (
            -- submissions
            select
                profile_id,
                updated_at::date as last_engagement_date
            from {{ ref('stg_deel_public__worker_document_submissions') }}

            union all
            -- signatures
            select
                profile_id,
                sign_date_time::date as last_engagement_date
            from {{ ref('stg_deel_public__worker_document_signatures') }}

            union all
            -- acknowledgements
            select
                profile_id,
                acknowledgement_date_time::date as last_engagement_date
            from {{ ref('stg_deel_public__worker_document_acknowledgements') }}
        ) as de
        inner join {{ ref('int_contracts') }} as c
            on
                de.profile_id = c.worker_profile_id
),

daily_profiles_w_documents_engagement as (
    select
        spine.date,
        spine.profile_id,
        spine.organization_id,
        'hr' as feature_category,
        'documents_engagement' as feature_name,
        'count_documents_engagements_last_180d' as metric_name,
        count(*) as metric_result
    from daily_profile_spine as spine
        inner join profiles_w_documents_engagement as pwde
            on
                spine.date between pwde.start_date and pwde.end_date
                and spine.profile_id = pwde.profile_id
                and spine.organization_id = pwde.organization_id
    group by all
),

profiles_w_roles_cte1 as (

    select
        current_date - 2 as start_date, -- setting start and end dates as current date due to lack of proper timestamps to establish historical tracking / this is temp solution
        current_date as end_date, -- setting start and end dates as current date due to lack of proper timestamps to establish historical tracking / this is temp solution
        profile_id,
        organization_id,
        'team_role' as role_type,
        role
    from {{ ref('int_team_profiles') }}
    where role is not null
    group by all

    union all

    select
        current_date - 2 as start_date, -- setting start and end dates as current date due to lack of proper timestamps to establish historical tracking / this is temp solution
        current_date as end_date, -- setting start and end dates as current date due to lack of proper timestamps to establish historical tracking / this is temp solution
        profile_id,
        organization_id,
        'org_role' as role_type,
        role
    from {{ ref('int_organization_profiles') }}
    where role is not null
    group by all
),

profiles_w_roles_cte2 as (
    select
        spine.date,
        pwr1.profile_id,
        pwr1.organization_id,
        'platform' as feature_category,
        'roles' as feature_name,
        'count_non_admin_roles_assigned' as metric_name,
        count(distinct pwr1.role) as metric_result
    from {{ ref('int_date') }} as spine
        inner join profiles_w_roles_cte1 as pwr1
            on
                spine.date between pwr1.start_date and pwr1.end_date
    group by 1, 2, 3, 4, 5, 6
    having
        listagg(iff(pwr1.role_type = 'org_role', pwr1.role, null), ',') not ilike '%ORGANIZATION_ADMIN%'
        and listagg(iff(pwr1.role_type = 'team_role', pwr1.role, null), ',') not ilike '%ADMIN%'
),

profile_feature_measures_union as ( -- Union all profile feature CTE's into one table
    select *
    from daily_ic_profiles_w_ongoing_advances

    union all

    select *
    from daily_ic_profiles_w_approved_pos_tx_card_transactions

    union all

    select *
    from daily_ic_profiles_used_early_withdrawal

    union all

    select *
    from daily_profiles_w_documents_engagement

    union all

    select *
    from profiles_w_roles_cte2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'profile_id', 'organization_id', 'metric_name']) }} as unique_key,
        *
    from profile_feature_measures_union
)

select *
from final
