-- salesforce_accounts

{{ config(
    schema = 'salesforce',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['bi_daily']
) }}

with accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

contacts as (
    select * from {{ ref('stg_salesforce_deel__contacts') }}
),

opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

accounts_daily as (
    select * from {{ ref('int_salesforce_accounts_daily') }}
),

account_activities as (
    select * from {{ ref('int_salesforce_activities') }}
),

demandbase_abm_account as (
    select * from {{ ref('demandbase_abm_account_ids') }}
),
/*Deadline to remove this temporary solution in 4 weeks (12.07.2024). This data should become available directly in Salesforce or by Demandbase data imports.*/

account_contacts as (
    select
        account_id,
        count(contact_id) as num_contacts
    from
        contacts
    group by 1
),

account_opportunities as (
    select
        account_id,
        count(opportunity_id) as num_opportunities,
        min(case when opportunity_type = 'New Business' then opportunity_created_at end) as first_new_biz_opp_created_at
    from
        opportunities
    group by 1
),

last_activity_by_role as (
    select
        a.account_id,
        max(a.activity_date) as last_activity_date,
        max(case when u.sales_role = 'GWC SDR' then a.activity_date end) as last_activity_date_gwc_sdr,
        max(case when u.sales_role = 'AE' then a.activity_date end) as last_activity_date_ae,
        max(case when u.sales_role = 'GWC' then a.activity_date end) as last_activity_date_gwc,
        max(case when u.sales_role = 'SDR' then a.activity_date end) as last_activity_date_sdr
    from account_activities as a
        left join users as u
            on a.activity_owner_id = u.user_id
    where
        a.is_past = true -- task completed in the past
        and a.activity_type is not null -- reviewed and seemed irrelevant
        and a.activity_type != 'Other' -- mostly outreach task reminders
    group by 1
),

final as (
    select
        -- IDs
        accounts.account_id,
        accounts.organization_id,
        accounts.account_owner_id as account_owner_id_current,
        accounts_daily.account_owner_id as account_owner_id_account_creation,
        accounts.sdr_owner_id,
        accounts.bdr_account_owner_id,
        accounts_daily.account_onboarding_manager_id,
        accounts.account_alliance_manager_id,
        accounts.record_type_id,
        accounts.csm_id,
        accounts.peo_obm_id,
        accounts.parent_account_id,
        accounts.account_mobility_solutions_consultant_id,
        accounts.deel_it_solutions_consultant_id,
        accounts.hris_solutions_consultant_id,

        -- Strings
        accounts.account_name,
        accounts.account_website,
        accounts.account_csm_segment,
        accounts.account_billing_country_name,
        accounts.account_type,
        accounts.partner_ref_code,
        accounts.partner_type,
        accounts.partner_priority,
        accounts.bda_account_status,
        accounts.account_company_size,
        accounts.partner_channel,
        accounts.account_company_size_segment,
        accounts.account_industry,
        accounts.owned_entities,
        accounts.crunchbase_url,
        accounts.crunchbase_categories,
        accounts.crunchbase_acquired_by,
        accounts.crunchbase_country,
        accounts.crunchbase_latest_round_funding_type_series,
        accounts.crunchbase_all_investors,
        accounts.ae_territory_designation,
        accounts.sdr_territory_designation,
        accounts.current_contractor_eor_provider,
        accounts.potential_ics_discovery_notes,
        accounts.account_tags,
        accounts.accelerator,
        demandbase_abm_account.quarter,

        -- Numerics
        accounts.account_initial_mrr,
        account_contacts.num_contacts,
        account_opportunities.num_opportunities,
        accounts.pre_qualification_completion_score,
        accounts.account_status,
        accounts.account_source,
        accounts.crunchbase_rank,
        accounts.crunchbase_latest_round_money_raised_in_usd,
        accounts.crunchbase_number_of_acquisitions,
        accounts.total_workforce,
        accounts.total_workforce_nam,
        accounts.total_workforce_latam,
        accounts.total_workforce_emea,
        accounts.total_workforce_apac,
        accounts.potential_ics,

        -- Booleans
        accounts.is_reseller,
        coalesce(demandbase_abm_account.is_paid_abm, false) as is_demandbase_paid_abm_account,
        coalesce(demandbase_abm_account.is_lifecycle_abm, false) as is_demandbase_lifecycle_abm_account,
        accounts.is_opted_out_of_reference_participation,
        accounts.is_opted_out_of_client_testimonial,

        -- Timestamps
        accounts.account_created_at,
        accounts.bda_account_status_date,
        accounts.crunchbase_latest_round_date,
        account_opportunities.first_new_biz_opp_created_at,
        accounts.am_ae_handoff_date,
        last_activity_by_role.last_activity_date,
        last_activity_by_role.last_activity_date_gwc_sdr,
        last_activity_by_role.last_activity_date_ae,
        last_activity_by_role.last_activity_date_gwc,
        last_activity_by_role.last_activity_date_sdr,

        -- Demandbase Account Data
        accounts.demandbase_journey_stage_status,
        accounts.demandbase_pipeline_prediction_score,
        accounts.demandbase_qualification_score
    from
        accounts
        left join accounts_daily
            on
                accounts.account_id = accounts_daily.account_id
                and accounts.account_created_at::date = accounts_daily.partition_date
        left join account_contacts
            on accounts.account_id = account_contacts.account_id
        left join account_opportunities
            on accounts.account_id = account_opportunities.account_id
        left join demandbase_abm_account
            on accounts.account_id = demandbase_abm_account.account_id
        left join last_activity_by_role
            on accounts.account_id = last_activity_by_role.account_id
)

select * from final
