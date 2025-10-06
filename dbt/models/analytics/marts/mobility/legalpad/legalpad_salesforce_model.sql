-- legalpad_salesforce_model.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'lead_id',
    tags = ['legalpad']
  )
}}

with upsell_check as (
    select
        opportunity_id,
        rank() over (partition by account_id order by close_date asc) as deal_num,
        deal_num > 1 as is_upsell_deal
    from {{ ref('stg_salesforce_legalpad__opportunity') }}
    where stage_name = 'Closed Won'
),

salesforce_model as (
    select distinct
        -- surrogate_key
        {{ dbt_utils.generate_surrogate_key(['l.lead_id', 'o.opportunity_id', 'a.account_id']) }} as sf_model_surrogate_key,

        -- lead fields
        l.lead_id,
        l.owner_id,
        l.converted_contact_id,
        l.name,
        l.first_name,
        l.last_name,
        l.state,
        l.status,
        coalesce(l.lead_score, l.lead_score_for_eb_2) as lead_score_composite,
        l.lead_score,
        l.lead_score_for_eb_2,
        l.sdr_lead_score,
        l.is_converted,
        l.is_opted_out_of_email,
        l.citizenship_nationality,
        l.immigration_status_history,
        l.country,
        l.industry,
        l.company_size,
        l.lead_source,
        l.visa_type,
        l.lead_stage,
        l.sdr_status,
        l.no_show_cp,
        l.chilipiper_queue,
        l.last_distro_route_cp,
        l.meeting_type_cp,
        l.meeting_scheduled_date,
        l.booking_status_cp,
        l.chilipiper_router,
        l.distro_assigned_cp,
        l.type_of_advertisement,
        l.original_source,
        l.original_source_drilldown_1,
        l.original_source_drilldown_2,
        l.original_source_drilldown_3,
        l.original_source_drilldown_4,
        l.how_can_we_help,
        l.how_did_you_discover_legalpad,
        l.which_social_media_platform_from,
        l.other_how_did_you_discover_legalpad,
        l.created_date,
        l.converted_date,

        -- opportunity fields
        o.opportunity_id,
        o.owner_id as opp_owner_id,
        o.deel_salesforce_opportunity_id,
        o.account_executive_c,
        o.beneficiary_c,
        o.name as opportunity_name,
        o.stage_name,
        o.is_won,
        o.is_closed,
        uc.is_upsell_deal,
        o.closed_lost_reason,
        o.substage_ae_hold,
        o.forecast_category,
        o.forecast_category_name,
        o.type_of_visas,
        o.deel_opportunity_type,
        o.amount,
        o.probability,
        o.close_date,
        datediff(day, o.mr_entered_stage_date_qualified, o.mr_entered_stage_date_booked) as days_from_qualified_to_booked,
        o.fiscal,
        o.fiscal_year,
        o.fiscal_quarter,
        o.created_date as opp_created_date,
        o.mr_entered_stage_date_booked,
        o.mr_entered_stage_date_nurturing,
        o.mr_entered_stage_date_qualified,
        o.mr_entered_stage_date_closed_won,
        o.mr_entered_stage_date_agreement_sent,
        o.mr_entered_stage_date_new_opportunity,
        o.mr_entered_stage_date_introduced_to_ae,
        o.last_stage_change_date,
        coalesce(o.last_stage_change_date, o.created_date) < current_date - 60 and o.is_closed = false as is_opportunity_stale,
        o.has_moved_through_stages,

        -- account fields
        a.account_id,
        a.account_name,
        a.billing_contact_name,
        a.billing_city,
        a.billing_state,
        a.billing_country,
        a.deel_salesforce_account_id
    from
        {{ ref('stg_salesforce_legalpad__lead') }} as l
        full outer join {{ ref('stg_salesforce_legalpad__opportunity') }} as o
            on l.converted_opportunity_id = o.opportunity_id
        left join {{ ref('stg_salesforce_legalpad__account') }} as a
            on a.account_id = coalesce(o.account_id, l.converted_account_id)
        left join upsell_check as uc
            on o.opportunity_id = uc.opportunity_id
)

select *
from salesforce_model
