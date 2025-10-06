-- int_root_causes.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

--0 zendesk_support_deel__tickets sourced directly from ZD, Agent can update the AI-assigned RC in Zendesk UI
--1 stg_data_science_deel__zendesk_ticket_summary @rhys forms the source of data for (2) so is actively maintained
--2 stg_data_science_deel__deel_ai_tagging_contextual_root_cause_agent @Rhys do not come from a predefined list, rather represent recurrent themes
--3a stg_data_science_deel__ai_root_cause --ML/AI model assigns a RC from the predefined taxonomy list to CS Agent conversations every 2 hours to be revamped by @andrei
--3b stg_data_science_deel__deel_ai_root_cause --ML/AI model assigns a RC to Deel-AI conversations 1 day after the most recent message to be revamped by @andrei

with stg_zd_tickets_0 as ( -- Owner: @steven.underwood | Source: Sourced directly from Zendesk. Agents can update the AI-assigned root cause in the Zendesk UI.
    select
        ticket_id,
        deel_ai_conversation_id,
        custom_root_cause_support as zd_rc_0,
        root_cause_selector_app as zd_rc_from_new_app_0, --new WIP RC Workflow selector in ZD UI led by OpsX, If successful, this workflow is expected to replace the standard root cause process.
        custom_product_team -- to check if still valid for all tickets after refactoring
    from {{ ref ('stg_zendesk_support_deel__tickets') }}
),

stg_ds_zd_summary_1 as ( -- Owner: @rhys.thompson | Source: Uses raw Zendesk ticket transcripts between end-users & agents to generate summaries and itemized lists of issues via OpenAI. Serves as the data source for contextual_tagging(2).
    select
        ticket_id,
        issue_summary as ds_zd_rc_summary_1,
        issue_itemised as ds_zd_rc_itemised_1
    from {{ ref ('stg_data_science_deel__zendesk_ticket_summary') }}
),

stg_ds_zd_contextual_2 as ( -- Owner: @rhys.thompson | Source: Extracts the contextual root causes from the summaries in stg_ds_zd_summary_1 (1)
    select
        ticket_id,
        ai_zd_root_cause_category as ds_zd_rc_contextual_category_2,
        ai_zd_root_cause_subcategory as ds_zd_rc_contextual_subcategory_2,
        ai_zd_root_cause_summary as ds_zd_rc_contextual_summary_2,
        ai_zd_root_cause_top_issues as ds_zd_rc_contextual_top_issues_2,
        ai_zd_root_cause_category_probability as ds_zd_rc_contextual_category_probability_2,
        ai_zd_root_cause_subcategory_probability as ds_zd_rc_contextual_subcategory_probability_2
    from {{ ref ('stg_data_science_deel__deel_ai_tagging_contextual_root_cause_agent') }}
),

stg_ds_ai_summary_1 as ( -- Owner: @rhys.thompson | Source: Uses raw Chatbot transcripts between end-users & DEEL AI to generate summaries and itemized lists of issues via OpenAI. Serves as the data source for contextual_tagging(2).
    select
        conversation_id as deel_ai_conversation_id,
        issue_summary as ds_ai_rc_summary_1,
        issue_itemised as ds_ai_rc_itemised_1
    from {{ ref ('stg_data_science_deel__deel_ai_conversation_summary') }}
),

stg_ds_ai_contextual_2 as ( -- Owner: @rhys.thompson | Source: Extracts the contextual root causes from the summaries in stg_ds_ai_summary_1 (1)
    select
        conversation_id as deel_ai_conversation_id,
        ai_root_cause_category as ds_ai_rc_contextual_category_2,
        ai_root_cause_subcategory as ds_ai_rc_contextual_subcategory_2,
        ai_root_cause_summary as ds_ai_rc_contextual_summary_2,
        ai_root_cause_top_issues as ds_ai_rc_contextual_top_issues_2,
        ai_root_cause_category_probability as ds_ai_rc_contextual_category_probability_2,
        ai_root_cause_subcategory_probability as ds_ai_rc_contextual_subcategory_probability_2
    from {{ ref ('stg_data_science_deel__deel_ai_tagging_contextual_root_cause_ai') }}
),

stg_ds_zd_rc_3 as ( -- Owner: @andrejs.delmans | Source: ML/AI model assigns a RC to ZD CX Agent conversations every 2 hours -- to be revamped
    select
        ticket_id,
        ai_root_cause as ds_zd_rc_3
    from {{ ref ('stg_data_science_deel__ai_root_cause') }}
),

stg_ds_ai_rc_3 as ( -- Owner: @andrejs.delmans | Source: ML/AI model assigns a RC to Deel-AI conversations 1 day after the most recent message -- to be revamped
    select
        deel_ai_conversation_id,
        root_cause as ds_ai_rc_3
    from {{ ref ('stg_data_science_deel__deel_ai_root_cause') }}
),

legacy_root_cause_mapping as (
    /*
    This CTE brings in a the old mapping model for tickets created before 30th october 2024.
    The model is filtered to only keep tickets BEFORE this date.
    This is to avoid making historical changes to more recent tickets.
    This legacy model should not be referenced anywhere else
    */
    select *
    from {{ ref('int_zendesk_support_deel__legacy_ticket_root_causes') }}
),

root_causes_custom_mappings_old_taxonomy as ( -- Owner: @steven.underwood | Source: Zendesk object that stores the RC–Domain–Vertical mapping spreadsheet maintained by the Apps & Automations team.
    select *
    from {{ ref('int_zendesk_support_deel__root_cause_mapping') }}
),

root_causes_custom_mappings_new_taxonomy as ( -- Owner: @steven.underwood | Source: Zendesk object that stores the RC–Domain–Vertical mapping spreadsheet maintained by the Apps & Automations team.
    select *
    from {{ ref('stg_zendesk_support_deel__root_causes_custom_object_mapping') }}
),

zd_tickets as (
    select

        t.ticket_id,
        t.deel_ai_conversation_id,

        --0 Zendesk RC - Original field
        t.zd_rc_0,
        coalesce(legacy_rc.legacy_custom_domain, dptm.domain_label) as zd_rc_0_domain, -- coalesce takes legacy values from before 30th October 2024
        coalesce(legacy_rc.legacy_custom_product_team, dptm.product_team_label) as zd_rc_0_product_team, -- coalesce takes legacy values from before 30th October 2024
        coalesce(dptm.business_unit, 'no_business_unit_attributed') as zd_rc_0_business_unit, -- will update these to the lines below once columns are added to root cause table
        coalesce(dptm.primary_product_code, 'no_primary_product_attributed') as zd_rc_0_primary_product_code,
        coalesce(legacy_rc.root_cause_team, dptm.product_vertical_label) as zd_rc_0_product_vertical,

        --0 Zendesk RC - New App Selector temp for comparison between original RC field & Root Cause Selector app
        t.zd_rc_from_new_app_0,
        dptm1.rc_domain as zd_rc_from_new_app_0_domain,
        dptm1.rc_product_team as zd_rc_from_new_app_0_product_team,
        null as zd_rc_from_new_app_0_product_vertical,

        --3 Zendesk RC - DS Assigned RC (3)
        zd_rc_3.ds_zd_rc_3,
        dptm2.domain_label as ds_zd_rc_3_domain,
        dptm2.product_team_label as ds_zd_rc_3_product_team,
        dptm2.product_vertical_label as ds_zd_rc_3_product_vertical,

        --1 Zendesk RC - DS Summary (1)
        zd_summary_1.ds_zd_rc_summary_1,
        zd_summary_1.ds_zd_rc_itemised_1,

        --2 Zendesk RC - DS Contextual (2)
        zd_contextual_2.ds_zd_rc_contextual_category_2,
        zd_contextual_2.ds_zd_rc_contextual_subcategory_2,
        zd_contextual_2.ds_zd_rc_contextual_summary_2,
        zd_contextual_2.ds_zd_rc_contextual_top_issues_2,
        zd_contextual_2.ds_zd_rc_contextual_category_probability_2,
        zd_contextual_2.ds_zd_rc_contextual_subcategory_probability_2


    from stg_zd_tickets_0 as t
        left join legacy_root_cause_mapping as legacy_rc -- relevant only for ticket before 29th Oct 2024
            on t.ticket_id = legacy_rc.ticket_id
        left join root_causes_custom_mappings_old_taxonomy as dptm
            on t.zd_rc_0 = dptm.root_cause_raw_name
        left join root_causes_custom_mappings_new_taxonomy as dptm1
            on t.zd_rc_from_new_app_0 = dptm1.root_cause_raw_name
        left join stg_ds_zd_rc_3 as zd_rc_3
            on t.ticket_id = zd_rc_3.ticket_id
        left join root_causes_custom_mappings_old_taxonomy as dptm2
            on zd_rc_3.ds_zd_rc_3 = dptm2.root_cause_raw_name
        left join stg_ds_zd_summary_1 as zd_summary_1
            on t.ticket_id = zd_summary_1.ticket_id
        left join stg_ds_zd_contextual_2 as zd_contextual_2
            on t.ticket_id = zd_contextual_2.ticket_id
),

ai_conversations as (
    select

        --1 Deel AI RC - DS Summary (1)
        coalesce(ai_summary_1.deel_ai_conversation_id, ai_contextual_2.deel_ai_conversation_id, ai_rc_3.deel_ai_conversation_id)
            as deel_ai_conversation_id,
        ai_summary_1.ds_ai_rc_summary_1,
        ai_summary_1.ds_ai_rc_itemised_1,

        --2 Deel AI RC - DS Contextual (2)
        ai_contextual_2.ds_ai_rc_contextual_category_2,
        ai_contextual_2.ds_ai_rc_contextual_subcategory_2,
        ai_contextual_2.ds_ai_rc_contextual_summary_2,
        ai_contextual_2.ds_ai_rc_contextual_top_issues_2,
        ai_contextual_2.ds_ai_rc_contextual_category_probability_2,
        ai_contextual_2.ds_ai_rc_contextual_subcategory_probability_2,

        --3 Deel AI RC - DS Assigned RC (3)
        ai_rc_3.ds_ai_rc_3

    from
        stg_ds_ai_summary_1 as ai_summary_1
        full outer join stg_ds_ai_contextual_2 as ai_contextual_2 -- full outer join as there are records in both tables that don't exist in the other
            on ai_summary_1.deel_ai_conversation_id = ai_contextual_2.deel_ai_conversation_id
        full outer join stg_ds_ai_rc_3 as ai_rc_3 -- full outer join as there are records in both tables that don't exist in the other
            on coalesce(ai_summary_1.deel_ai_conversation_id, ai_contextual_2.deel_ai_conversation_id) = ai_rc_3.deel_ai_conversation_id
),

final as (
    select
        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['t.ticket_id', 'ai.deel_ai_conversation_id']) }} as unique_key,

        -- IDs
        t.ticket_id,
        ai.deel_ai_conversation_id,

        -- Zendesk RC - Original field
        t.zd_rc_0,
        t.zd_rc_0_domain,
        t.zd_rc_0_product_team,
        t.zd_rc_0_business_unit,
        t.zd_rc_0_primary_product_code,
        t.zd_rc_0_product_vertical,

        -- Zendesk RC - New App Selector
        t.zd_rc_from_new_app_0,
        t.zd_rc_from_new_app_0_domain,
        t.zd_rc_from_new_app_0_product_team,
        t.zd_rc_from_new_app_0_product_vertical,

        -- Zendesk RC - DS Assigned RC (3)
        t.ds_zd_rc_3, -- to be revamped
        t.ds_zd_rc_3_domain,
        t.ds_zd_rc_3_product_team,
        t.ds_zd_rc_3_product_vertical,

        -- Zendesk RC - DS Summary (1)
        t.ds_zd_rc_summary_1,
        t.ds_zd_rc_itemised_1,

        -- Zendesk RC - DS Contextual (2)
        t.ds_zd_rc_contextual_category_2,
        t.ds_zd_rc_contextual_subcategory_2,
        t.ds_zd_rc_contextual_summary_2,
        t.ds_zd_rc_contextual_top_issues_2,
        t.ds_zd_rc_contextual_category_probability_2,
        t.ds_zd_rc_contextual_subcategory_probability_2,

        -- Deel AI RC - DS Summary (1)
        ai.ds_ai_rc_summary_1,
        ai.ds_ai_rc_itemised_1,

        -- Deel AI RC - DS Contextual (2)
        ai.ds_ai_rc_contextual_category_2,
        ai.ds_ai_rc_contextual_subcategory_2,
        ai.ds_ai_rc_contextual_summary_2,
        ai.ds_ai_rc_contextual_top_issues_2,
        ai.ds_ai_rc_contextual_category_probability_2,
        ai.ds_ai_rc_contextual_subcategory_probability_2,

        -- Deel AI RC - DS Assigned RC (3)
        ai.ds_ai_rc_3 -- to be revamped

    from zd_tickets as t

        full outer join ai_conversations as ai -- full outer join as there are records in both tables that don't exist in the other
            on t.deel_ai_conversation_id = ai.deel_ai_conversation_id
)

select *
from final
