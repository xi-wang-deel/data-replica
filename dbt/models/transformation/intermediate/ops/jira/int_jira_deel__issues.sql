-- int_jira_deel__issues.sql


{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['jira']
) }}

with active_customfields as ( -- noqa: PRS
    select *
    from {{ ref('base_jira_deel__customfields') }}
),

issue as (
    select *
    from {{ ref('base_jira_deel__issues') }}
),

int_jira_changelogs as (
    select
        ch.*,
        iff(
            ch.field_name = 'Status' and i.created_at != ch.field_updated_at,
            ch.field_name_sequence_order_asc,
            null
        ) as status_update_order_asc,
        iff(ch.field_name = 'Status', ch.field_name_sequence_order_desc, null)
            as status_update_order_desc,
        -- this field returns the next status category that is not "Done" (ie. To Do or In Progress).
        -- If the issue does not enter To Do or In Progress category in the future, this will return null
        -- we use this later on to calculate the resolution date of the issue by taking the minimum timestamp
        lead(iff(ch.issue_status_category = 'Done', null, ch.field_value_name)) ignore nulls
            over (partition by ch.issue_id order by ch.field_updated_at) as next_non_done_field_value
    from {{ ref('base_jira_deel__field_history') }} as ch
        left join issue as i
            on ch.issue_id = i.issue_id
),

jira_user as (
    select *
    from {{ ref('stg_jira_deel__user') }}
),

source_epic as (
    select source_epic.*
    from {{ ref('stg_jira_deel__epic') }} as source_epic
        left join issue as issues
            on source_epic.epic_issue_id = issues.issue_id
    where issues.issue_id is not null
),

comment as (
    select
        id,
        issue_id,
        created,
        updated
    from {{ ref('stg_jira_deel__comment') }}
),

issue_link as (
    select *
    from {{ ref('stg_jira_deel__issue_link') }}
),

deel_org_chart as (
    select *
    from {{ ref('int_deel_hr_deel_org_chart') }}
),

jira_groups_mapping as (
    select *
    from {{ ref('stg_google_sheets_deel__jira_manual_mappings_groups') }}
),

gtm_product_feature_details as (
    select
        product_feature_list,
        product_team,
        product_vertical,
        product_manager,
        product_head,
        product_director,
        engineering_manager,
        engineering_director,
        row_number() over (
            partition by product_feature_list
            order by
                -- fewest nulls first
                (
                    case when product_team is null then 1 else 0 end
                    + case when product_vertical is null then 1 else 0 end
                    + case when product_manager is null then 1 else 0 end
                    + case when product_head is null then 1 else 0 end
                    + case when product_director is null then 1 else 0 end
                    + case when engineering_manager is null then 1 else 0 end
                    + case when engineering_director is null then 1 else 0 end
                ) asc
        ) as row_rank
    from {{ ref('stg_google_sheets_deel__product_feature_list_and_scope') }}
),

active_issue_field_history_fields as ( --retrieve all active_issue_field_history fields
    select
        {{ dbt_utils.star(from=ref('base_jira_deel__customfields'),
            except=['current_release_date', 'opsf_simplesat_survey_id', 'organization_id', 'gsc_okr_type', 'gsc_okr_type2', 'gsc_weekly_score', 'gsc_weekly_score2',
        'goisd_additional_score_1', 'goisd_additional_score_1_b', 'goisd_additional_score_2', 'goisd_additional_score_2_b', 'has_code_changes',
        'legal_request_type', 'legal_request_type2', 'gsc_weekly_score_week', 'gsc_weekly_score_week2', 'zd_escalator',
        'oshd_is_bug', 'legal_amount_to_be_refunded', 'legal_issue_category', 'contractor_email1', 'contractor_email2', 'withdrawal_provider',
        'epic_value', 'epic_value2', 'fincrime_type_of_review_requested', 'fincrime_type_of_review_requested2', 'decline_reason', 'decline_reason2',
        'employment_country', 'all_countries_multiselect_1', 'all_countries_multiselect_2', 'all_countries_multiselect_3', 'withdrawal_currency', 'gtm_item', 'gtm_item2',
        'gtm_product_ops_manager', 'gtm_product_ops_manager2', 'gtm_product_vertical', 'gtm_product_vertical2', 'pf_product_vertical', 'gtm_product_team',
        'gtm_product_team2', 'issue_domain', 'issue_domain2', 'opsf_issue_manager', 'customfield_10355_manager', 'customfield_14965_sentry_code_owner', 'customfield_15044_sentry_code_owner',
        'pf_desired_solution', 'customfield_12775_desired_solution', 'customfield_12841_desired_solution', 'customfield_15091_oshd_subcategory_deel_engage_performance',
        'customfield_15092_oshd_subcategory_deel_engage_learning', 'customfield_15093_oshd_subcategory_deel_engage_career', 'customfield_15094_oshd_subcategory_deel_engage_surveys',
        'customfield_15095_oshd_subcategory_deel_engage_ats', 'customfield_20574_oshd_subcategory_benefits', 'customfield_15090_main_category_deel_engage', 'customfield_10890_documentation_gtm', 'customfield_11177_documentation_gtm',
        'customfield_19954_manager', 'customfield_19961_manager',
        'customfield_19955_deduction_type', 'customfield_19969_deduction_type',
        'customfield_19956_link_to_bug_outage', 'customfield_19973_link_to_bug_outage',
        'customfield_19957_link_to_hofy_support_ticket', 'customfield_19974_link_to_hofy_support_ticket',
        'customfield_19958_link_to_project_output', 'customfield_19975_link_to_project_output',
        'customfield_19959_other_link', 'customfield_19976_other_link',
        'customfield_19979_event_time_confirmation', 'customfield_19981_event_time_confirmation',
        'customfield_19978_deduction_claim_in_mins', 'customfield_19980_deduction_claim_in_mins'

        ]) }},
        --l2_and_l3_main_or_sub_category logic
        coalesce(
            acf.oshd_subcategory_deleted1,
            acf.oshd_subcategory_deleted2,
            acf.oshd_subcategory_deleted3,
            acf.oshd_subcategory_deleted4,
            acf.oshd_subcategory_deleted5,
            acf.oshd_subcategory_deleted6,
            acf.oshd_subcategory_deleted7,
            acf.oshd_subcategory_deleted8,
            acf.oshd_subcategory_deleted9,
            acf.oshd_subcategory_deleted10,
            acf.oshd_subcategory_deleted11,
            acf.oshd_subcategory_deleted12,
            acf.oshd_subcategory_deleted13,
            acf.oshd_subcategory_deleted14,
            acf.oshd_subcategory_deleted15,
            acf.oshd_subcategory_deleted16,
            acf.oshd_subcategory__integrations,
            acf.oshd_subcategory__eor,
            acf.oshd_subcategory__invoices,
            acf.oshd_subcategory__eor_refunds,
            acf.oshd_subcategory__invoice_and_payroll,
            acf.oshd_subcategory__hr_support,
            acf.oshd_subcategory__off_boarding,
            acf.oshd_subcategory__on_boarding,
            acf.oshd_subcategory__contractor_withdrawal,
            acf.oshd_subcategory__deel_advance_and_early_withdrawal,
            acf.oshd_subcategory__deel_card,
            acf.oshd_subcategory__eor_salary_payments,
            acf.oshd_subcategory__fintech_invoices,
            acf.oshd_subcategory__onboarding2,
            acf.oshd_subcategory__platform,
            acf.oshd_subcategory__eor_change_contract_details,
            acf.oshd_subcategory__core_ops_general_invoice,
            acf.oshd_subcategory__core_ops_general_payments_requests,
            acf.oshd_subcategory__core_ops_general_pension,
            acf.oshd_subcategory__ic_contracts_contracts_extra,
            acf.oshd_subcategory__ic_contracts_contracts_core,
            acf.oshd_subcategory__payment_status,
            acf.oshd_subcategory__techops_others,
            acf.oshd_subcategory__ea_redlines_custom_requests,
            acf.oshd_subcategory__product_api,
            acf.oshd_subcategory__contractor_withdrawal_others,
            acf.oshd_subcategory__global_payroll_bugs,
            acf.oshd_subcategory__deposits_exceptions,
            acf.oshd_subcategory__internal_tools,
            acf.oshd_subcategory__msa_addendums,
            acf.oshd_subcategory__embedded_payroll_bugs,
            acf.customfield_13771_sub_category_deel_peo_entity,
            acf.customfield_14625_oshd_subcategory_managed_hr_and_client_consulting,
            acf.customfield_15091_oshd_subcategory_deel_engage_performance,
            acf.customfield_15092_oshd_subcategory_deel_engage_learning,
            acf.customfield_15093_oshd_subcategory_deel_engage_career,
            acf.customfield_15094_oshd_subcategory_deel_engage_surveys,
            acf.customfield_15095_oshd_subcategory_deel_engage_ats,
            acf.customfield_20574_oshd_subcategory_benefits
        ) as oshd_subcategory,
        coalesce(
            acf.main_category_deleted1,
            acf.main_category_deleted2,
            acf.main_category__ic_contracts,
            acf.main_category__integrations,
            acf.main_category__payments,
            acf.main_category__growth_product,
            acf.main_category__hris,
            acf.main_category__payroll,
            acf.main_category__msa_addendums,
            acf.main_category__embedded_payroll_bugs,
            acf.customfield_13770_main_category_deel_peo,
            acf.customfield_15090_main_category_deel_engage
        ) as l2_and_l3_main_or_sub_category,
        acf.organization_id as organization_id,
        acf.current_release_date::date as current_release_date,
        acf.opsf_simplesat_survey_id::integer as opsf_simplesat_survey_id,
        coalesce(acf.gsc_okr_type, acf.gsc_okr_type2) as gsc_okr_type,
        coalesce(acf.gsc_weekly_score, acf.gsc_weekly_score2, acf.gsc_weekly_score3) as gsc_weekly_score,
        coalesce(acf.gsc_weekly_score_week, acf.gsc_weekly_score_week2, acf.gsc_weekly_score_week3) as gsc_weekly_score_week,
        coalesce(acf.goisd_additional_score_1, acf.goisd_additional_score_1_b) as goisd_additional_score_1,
        coalesce(acf.goisd_additional_score_2, acf.goisd_additional_score_2_b) as goisd_additional_score_2,
        iff(acf.has_code_changes != '{}', 1, null) as has_code_changes,
        coalesce(acf.legal_request_type, acf.legal_request_type2) as legal_request_type,
        iff(
            acf.corresponding_type_of_this_request not in ('Common', 'Gap', 'Complex', 'Incorrectly Requested'),
            acf.corresponding_type_of_this_request,
            null
        ) as oshd_gap_type,
        iff(acf.oshd_is_bug = 'Bug', true, null) as oshd_is_bug,
        split_part(split_part(acf.admin_link_to_the_profile, 'users/', 2), '/', 1) as vitally_id,
        acf.legal_amount_to_be_refunded as amount_to_be_refunded,
        acf.gm_country as escalation_onhold_on_other_team,
        acf.legal_issue_category as issue_category, -- changed join order tbc
        iff(acf.contractor_email1 ilike '%@%' and trim(acf.contractor_email1) not like '% %', trim(lower(acf.contractor_email1)), null)
            as contractor_email1,
        iff(acf.contractor_email2 ilike '%@%' and trim(acf.contractor_email2) not like '% %', trim(lower(acf.contractor_email2)), null)
            as contractor_email2,
        case
            when acf.withdrawal_provider ilike '%jpm%' then 'jpmorgan'
            when acf.withdrawal_provider = 'Bank Transfer (SWIFT / Local Bank)' then 'bts'
            when
                acf.withdrawal_provider not ilike '%jpm%'
                and acf.withdrawal_provider != 'Bank Transfer (SWIFT / Local Bank)'
                then lower(acf.withdrawal_provider)
        end as withdrawal_provider,
        substring(acf.withdrawal_currency, -3, 3) as withdrawal_currency,
        zd_user.name as zd_escalator,
        zd_user.support_team_lead as zd_escalator_team,
        zd_user.pod_affiliation as zd_escalator_pod,
        zd_user.user_age as zd_escalator_age,
        coalesce(acf.gtm_item, acf.gtm_item2) as gtm_item,
        coalesce(acf.epic_value, acf.epic_value2) as epic_value,
        coalesce(acf.fincrime_type_of_review_requested, acf.fincrime_type_of_review_requested2) as fincrime_type_of_review_requested,
        coalesce(acf.decline_reason, acf.decline_reason2) as decline_reason,
        coalesce(acf.employment_country, acf.all_countries) as employment_country,
        coalesce(acf.gtm_product_ops_manager, acf.gtm_product_ops_manager2) as gtm_product_ops_manager,
        coalesce(acf.gtm_product_vertical, acf.gtm_product_vertical2) as gtm_product_vertical,
        coalesce(acf.pf_product_vertical, acf.gtm_product_vertical2) as pf_product_vertical,
        coalesce(acf.gtm_product_team, acf.gtm_product_team2) as gtm_product_team,
        coalesce(acf.issue_domain, acf.issue_domain2) as issue_domain,
        acf.psd_quality_label_reason as gm_visa_type_array,
        coalesce(acf.opsf_issue_manager, acf.customfield_10355_manager) as opsf_issue_manager,
        coalesce(acf.customfield_15044_sentry_code_owner, acf.customfield_14965_sentry_code_owner) as customfield_14965_15044__sentry_code_owner,
        coalesce(acf.pf_desired_solution, acf.customfield_12775_desired_solution, acf.customfield_12841_desired_solution) as pf_desired_solution,
        coalesce(acf.customfield_11177_documentation_gtm, acf.customfield_10890_documentation_gtm) as customfield_10890_documentation_gtm,
        coalesce(acf.customfield_19954_manager, acf.customfield_19961_manager) as customfield_19954_manager,
        coalesce(acf.customfield_19955_deduction_type, acf.customfield_19969_deduction_type) as customfield_19955_deduction_type,
        coalesce(acf.customfield_19956_link_to_bug_outage, acf.customfield_19973_link_to_bug_outage) as customfield_19956_link_to_bug_outage,
        coalesce(acf.customfield_19957_link_to_hofy_support_ticket, acf.customfield_19974_link_to_hofy_support_ticket)
            as customfield_19957_link_to_hofy_support_ticket,
        coalesce(acf.customfield_19958_link_to_project_output, acf.customfield_19975_link_to_project_output)
            as customfield_19958_link_to_project_output,
        coalesce(acf.customfield_19959_other_link, acf.customfield_19976_other_link) as customfield_19959_other_link,
        coalesce(acf.customfield_19979_event_time_confirmation, acf.customfield_19981_event_time_confirmation)
            as customfield_19979_event_time_confirmation,
        try_to_number(coalesce(acf.customfield_19978_deduction_claim_in_mins, acf.customfield_19980_deduction_claim_in_mins))
            as customfield_19978_deduction_claim_in_mins,
        iff(
            acf.all_countries_multiselect_2 is not null,
            concat(
                acf.all_countries_multiselect_2,
                iff(acf.all_countries_multiselect_1 is not null, concat(', ', acf.all_countries_multiselect_1), ''),
                iff(acf.all_countries_multiselect_3 is not null, concat(', ', acf.all_countries_multiselect_3), '')
            ),
            iff(
                acf.all_countries_multiselect_1 is not null,
                concat(
                    acf.all_countries_multiselect_1,
                    iff(acf.all_countries_multiselect_3 is not null, concat(', ', acf.all_countries_multiselect_3), '')
                ),
                acf.all_countries_multiselect_3
            )
        ) as all_countries_multiselect,
        acf.all_countries_multiselect_1,
        acf.all_countries_multiselect_2,
        acf.all_countries_multiselect_3

    from
        active_customfields as acf
        left join {{ ref('stg_zendesk_support_deel__users') }} as zd_user
            on zd_user.user_id::string = acf.zd_escalator::string
),

int_jira_changelogs_fields as (--retrieve all int_jira_changelogs fields
    select
        ijc_fields.issue_id,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.status_update_order_asc = 2, ijc_fields.field_updated_at, null))
            as first_status_update_at,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.status_update_order_asc = 2, ijc_fields.field_value_name, null))
            as first_status_update,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.status_update_order_asc = 2, ijc_fields.author_name, null))
            as first_status_updated_by_user,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.status_update_order_desc = 1, ijc_fields.author_name, null))
            as last_status_updated_by_user,
        min(iff(ijc_fields.field_name = 'Status' and lower(ijc_fields.field_value_name) != 'To Do', ijc_fields.field_updated_at, null))
            as custom_mobility_status_start_at,
        max(
            iff(
                ijc_fields.field_name = 'Status' and ijc_fields.field_value_name in ('Done', 'Closed', 'Released', 'Resolved'),
                ijc_fields.field_updated_at,
                null
            )
        )
            as custom_mobility_status_done_at,
        min(
            iff(
                ijc_fields.field_name = 'Escalated to' and ijc_fields.is_update_active = true and ijc_fields.field_value_name is not null,
                ijc_fields.field_value_name,
                null
            )
        ) as escalated_to,
        min(iff(ijc_fields.field_name = 'High Value' and ijc_fields.field_value_name is not null, ijc_fields.field_value_name, null)) as high_value,
        min(
            iff(
                ijc_fields.field_name = 'Main-category - Payments'
                and ijc_fields.is_update_active = true
                and ijc_fields.field_value_name is not null,
                ijc_fields.field_value_name,
                null
            )
        ) as main_category__payments,
        min(
            iff(
                ijc_fields.field_name = 'Team Handling' and ijc_fields.is_update_active = true and ijc_fields.field_value_name is not null,
                ijc_fields.field_value_name,
                null
            )
        ) as team_handling,
        min(
            iff(
                ijc_fields.field_name = 'Team  Handling' and ijc_fields.is_update_active = true and ijc_fields.field_value_name is not null,
                ijc_fields.field_value_name,
                null
            )
        ) as team__handling,
        min(
            iff(
                ijc_fields.field_name = 'Team Handling' and ijc_fields.is_update_active = true and ijc_fields.field_value_name is not null,
                ijc_fields.field_value_name,
                null
            )
        ) as team_handling_last_update_at,
        min(
            iff(
                ijc_fields.field_name = 'Team  Handling' and ijc_fields.is_update_active = true and ijc_fields.field_value_name is not null,
                ijc_fields.field_value_name,
                null
            )
        ) as team__handling_last_update_at,
        count(iff(ijc_fields.field_name = 'Assignee' and ijc_fields.field_value_name is not null, ijc_fields.field_value_name, null))
            as number_of_total_assignees,
        count(iff(ijc_fields.field_name = 'Escalate to' and ijc_fields.field_value_name is not null, ijc_fields.field_value_name, null))
            as number_of_total_escalated_to,
        count(distinct iff(ijc_fields.field_name = 'Assignee' and ijc_fields.field_value_name is not null, ijc_fields.field_value_name, null))
            as number_of_distinct_assignees,
        count(distinct iff(ijc_fields.field_name = 'Escalate to' and ijc_fields.field_value_name is not null, ijc_fields.field_value_name, null))
            as number_of_distinct_escalated_to,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.field_value_name = 'Escalated', ijc_fields.field_value_name, null))
            as escalated_status_update,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.field_value_name = 'Escalated', ijc_fields.field_updated_at, null))
            as escalated_status_update_at,
        max(ijc_fields.field_updated_at) as last_field_update_date,
        max(iff(ijc_fields.field_name = 'Status' and ijc_fields.field_value_name ilike 'reopened', ijc_fields.field_updated_at, null))
            as last_reopening,
        sum(iff(ijc_fields.field_name = 'Status' and ijc_fields.field_value_name ilike 'reopened', 1, null)) as times_reopened,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.field_value_name = 'Enquiry', true, null)) as was_ever_on_3rd_party_enquiry_status,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.field_value_name = 'On the roadmap', true, null)) as was_ever_on_the_roadmap_status,
        min(iff(ijc_fields.field_name = 'Release date GTM', ijc_fields.field_value_name, null))::date as first_release_date,
        sum(iff(ijc_fields.field_name = 'Due date' and ijc_fields.field_value_name is not null, 1, null)) as pf_times_duedate_updated,

        min(iff(
            ijc_fields.field_name = 'What is lacking' and ijc_fields.is_update_active = true,
            ijc_fields.author_name, null
        )) as what_is_lacking_author_name,
        min(iff(
            ijc_fields.field_name = 'What type of Access is required?' and ijc_fields.is_update_active = true,
            ijc_fields.author_name, null
        )) as what_type_of_access_is_required_author_name,
        min(iff(
            ijc_fields.field_name = 'Reason for hand over' and ijc_fields.is_update_active = true,
            ijc_fields.author_name, null
        )) as reasons_for_handover_author_name,
        min(iff(ijc_fields.field_name = 'Due date' and ijc_fields.is_update_active = true, ijc_fields.field_value_name, null)) as pf_due_date,
        min(iff(ijc_fields.field_name = 'Time Spent' and ijc_fields.is_update_active = true, ijc_fields.field_value_raw, null))
            as timespent_on_ticket,
        min(iff(ijc_fields.field_name = 'Description' and ijc_fields.is_update_active = true, ijc_fields.field_value_name, null))
            as pf_description,
        min(iff(ijc_fields.field_name = 'Assignee' and ijc_fields.field_value_name is not null, ijc_fields.field_updated_at, null))
            as first_assigned_at,
        min(iff(ijc_fields.field_name = 'On Hold on other team' and ijc_fields.field_value_name = '3rd Party', true, null))
            as was_ever_onhold_on_3rd_party

    from
        int_jira_changelogs as ijc_fields
    group by 1
),

linked_issues_fields as (--retrieve all issue_link fields
    select
        issue_link.issue_id,
        min(aifhf.financial_implications) as caused_by_issue_financial_implications,
        array_agg(iff(issue_link.relationship = 'is caused by', issue_link.related_issue_id, null)) as caused_by_issue_ids,
        array_agg(iff(issue_link.relationship = 'is caused by', issues_p.issue_key, null)) as caused_by_issue_keys,
        array_agg(iff(issue_link.relationship = 'is caused by', issues_p.status_name, null)) as caused_by_issue_statuses,
        count(iff(issues_p.project_key = 'HOESD', 1, null)) as count_linked_hoesd_issues,
        count_linked_hoesd_issues > 0 as has_linked_hoesd_issues,
        count(iff(issues_p.project_key = 'DR', 1, null)) as count_linked_dr_issues,
        count_linked_dr_issues > 0 as has_linked_dr_issues
    from
        issue_link as issue_link
        left join active_issue_field_history_fields as aifhf
            on issue_link.related_issue_id = aifhf.issue_id
        left join issue as issues_p
            on issue_link.related_issue_id = issues_p.issue_id
    group by 1
),

parent_child_issues_fields as (--retrieve all aggregations by parent_id
    select
        issues.parent_id,
        count(issues.issue_id) as ct_child_issues,
        count(case when issues.status_name in ('Closed', 'Ready to Deploy', 'Done') then issues.issue_id end) as ct_closed_child_issues,
        min(ijc_fields.custom_mobility_status_start_at) as epic_child_earliest_start_date,
        max(ijc_fields.custom_mobility_status_done_at) as epic_child_latest_end_date

    from
        issue as issues
        left join int_jira_changelogs_fields as ijc_fields
            on issues.issue_id = ijc_fields.issue_id
    group by 1
),

epics_fields as (--retrieve all Epics info by epic_key/child&parent
    select
        issues0.issue_id as epic_issue_id,
        source_epic.epic_name,
        source_epic.epic_key,
        source_epic.epic_issue_id as epic_issue_id_direct,
        try_cast(aifhf.epic_value as integer) as epic_value,
        source_epic1.epic_issue_id as epic_value_issue_id,
        source_epic1.epic_key as epic_value_key,
        source_epic1.epic_name as epic_value_name,
        coalesce(issues.issue_id, issues2.issue_id, issues3.issue_id, issues4.issue_id) as top_epic_issue_id,
        coalesce(issues.issue_key, issues2.issue_key, issues3.issue_key, issues4.issue_key) as top_epic_key,
        coalesce(issues.issue_summary, issues2.issue_summary, issues3.issue_summary, issues4.issue_summary) as top_epic_name,
        issues4.issue_id as epic_parent_id_issue_id,
        issues4.issue_key as epic_parent_id_issue_key,
        issues4.issue_summary as epic_parent_id_issue_summary,
        source_epic2.name as epic_parent1_epic_name,
        ijc_fields.high_value

    from
        issue as issues0
        left join source_epic as source_epic
            on issues0.issue_key = source_epic.epic_key
        left join active_issue_field_history_fields as aifhf
            on issues0.issue_id = aifhf.issue_id
        left join source_epic as source_epic1
            on aifhf.epic_value::string = source_epic1.epic_issue_id::string
        left join issue as issues4
            on
                issues0.parent_id = issues4.issue_id
                and issues0.parent_id is not null
        left join issue as issues3
            on
                issues4.parent_id = issues3.issue_id
                and issues4.parent_id is not null
        left join issue as issues2
            on
                issues3.parent_id = issues2.issue_id
                and issues3.parent_id is not null
        left join issue as issues
            on
                issues2.parent_id = issues.issue_id
                and issues2.parent_id is not null
        left join source_epic as source_epic2
            on source_epic2.epic_key = coalesce(issues.issue_key, issues2.issue_key, issues3.issue_key, issues4.issue_key)
        left join int_jira_changelogs_fields as ijc_fields
            on ijc_fields.issue_id = coalesce(try_cast(aifhf.epic_value as integer), issues4.issue_id, source_epic.epic_issue_id)
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16
),

last_comment as (--retrieve Comments aggregated info
    select
        comments.issue_id,
        max(comments.updated) as last_comment_date
    from comment as comments
    group by 1
),

sla_starting_timer as (--retrieve SLA info
    select
        issues.issue_id,
        coalesce(ijc_fields.last_reopening, issues.created_at) as sla_starting_timer,
        iff(
            datediff('day', coalesce(ijc_fields.last_reopening, issues.created_at), current_date()) > 30,
            ' 30 days +',
            to_char(coalesce(ijc_fields.last_reopening, issues.created_at), 'yyyy-mm-dd')
        ) as sla_starting_timer_category
    from
        issue as issues
        left join int_jira_changelogs_fields as ijc_fields
            on issues.issue_id = ijc_fields.issue_id
),

first_response_time as (--retrieve aggregated custom FRT/comments after SLA was triggered
    select
        issues.issue_id,
        issues.sla_starting_timer,
        min(comments.created) as first_response_time,
        count(comments.id) as number_of_comments
    from
        sla_starting_timer as issues
        left join comment as comments
            on issues.issue_id = comments.issue_id
    where
        issues.sla_starting_timer < comments.created
    group by 1, 2
),

resolved_date as ( -- calculated the resolved date of the issue by taking the timestamp that the issue moves into 'Done' for the last time
    select
        issue_id,
        min(iff(issue_status_category = 'Done', field_updated_at, null)) as resolved_at
    from
        int_jira_changelogs
    where next_non_done_field_value is null
    group by 1
),

csat_agent as (
    select
        i.issue_id,
        max_by(ch.assigned_user_id, ch.field_updated_at) as assigned_user_id
    from
        active_issue_field_history_fields as i
        left join int_jira_changelogs as ch
            on
                i.issue_id = ch.issue_id
                and ch.field_name = 'Assignee'
                and i.customfield_10090_satisfaction_rating_date::timestamp >= ch.field_updated_at
    group by 1
),

final as ( -- final to combine all CTEs
    select
        ilspr.issue_id,
        ilspr.created_at,
        ilspr.issue_key,
        ilspr.issue_summary,
        ilspr.issue_description,
        ilspr.risk_issue_summary,
        ilspr.risk_issue_description,
        ilspr.resolution,
        ilspr.resolved_at as jira_display_resolved_at,
        iff(ilspr.status_category = 'Done', coalesce(resolved.resolved_at, ilspr.resolved_at), null) as resolved_at_coalesce,
        ilspr.due_date,
        ilspr.project_key,
        ilspr.project_name,
        ilspr.project_category,
        ilspr.creator_id,
        ilspr.creator_name,
        ilspr.creator_email,
        ilspr.assignee_id,
        ilspr.assignee_name,
        ilspr.assignee_email,
        ilspr.is_assignee_account_deactivated,
        ilspr.lead_name,
        ilspr.reporter_id,
        ilspr.reporter_name,
        ilspr.reporter_email,
        ilspr.is_reporter_account_deactivated,
        ilspr.is_user_group_dev,
        ilspr.priority,
        ilspr.priority_order,
        ilspr.status_category,
        ilspr.status_name,
        ilspr.issue_type,
        ilspr.custom_issue_type, --used for group_category mapping
        ilspr.parent_id,
        ilspr.reporter_groups,
        ilspr.form_name,
        ilspr.is_reporter_employee_experience,
        iff(datediff('day', ilspr.created_at, current_date()) > 30, ' 30 days +', to_char(ilspr.created_at, 'yyyy-mm-dd')) as created_date_category,
        iff(resolved_at_coalesce is null, timestampdiff(day, ilspr.created_at, current_date()), null) as days_open,
        datediff('second', ilspr.created_at, resolved_at_coalesce) as seconds_to_resolution,
        datediff('hours', ilspr.created_at, resolved_at_coalesce) as hours_to_resolution,
        datediff('day', ilspr.created_at, resolved_at_coalesce) as days_to_resolution,--to be deleted

        -- assignee data
        assignee_org.department as assignee_department,
        assignee_org.manager_deel_work_email as assignee_direct_manager_email,
        assignee_org.manager_name as assignee_direct_manager_name,
        ---OSHD_subcategory & SOP fields
        aifhf.oshd_level,
        aifhf.oshd_subcategory as oshd_subcategory,
        aifhf.issue_domain,
        aifhf.l2_and_l3_main_or_sub_category,
        aifhf.customfield_10768_google_doc_link,
        aifhf.customfield_14047_opendeel_article,
        aifhf.customfield_14521_sop_tier,
        aifhf.customfield_14534_sop_team_lead,
        aifhf.customfield_14542_sop_central_qa_poc,
        aifhf.customfield_15989_l3_assignee,
        aifhf.customfield_21993_l3_decline_reason,
        aifhf.customfield_21994_l3_resolution_reason,
        try_to_number(aifhf.customfield_10089_satisfaction_rating) as customfield_10089_satisfaction_rating,
        try_to_date(aifhf.customfield_10090_satisfaction_rating_date) as customfield_10090_satisfaction_rating_date,
        csat.assigned_user_id as satisfaction_rating_agent_user_id,
        aifhf.customfield_17406_offboarding_stage,
        aifhf.customfield_10407_reason_of_escalation,
        aifhf.customfield_17407_reason_for_offboarding,
        aifhf.customfield_23353_termination_path,
        try_to_number(aifhf.customfield_14642_new_entity_id) as customfield_14642_new_entity_id,
        ---go_to_market_project
        ijc_fields.first_release_date,
        aifhf.current_release_date,
        aifhf.release_status,
        aifhf.release_pm,
        aifhf.product_ops,
        aifhf.release_tier,
        aifhf.gtm_item,
        aifhf.financial_implications,
        aifhf.gtm_product_vertical,
        aifhf.release_type,
        aifhf.stakeholders,
        aifhf.flag_if_any_of_the_following_apply_to_your_release,
        aifhf.gtm_who_is_impacted,
        aifhf.gtm_product_sla_compliance,
        aifhf.gtm_product_governance_compliance,
        aifhf.gtm_product_governance_epic_delays,
        aifhf.gtm_product_governance_closed_tickets,
        aifhf.gtm_stakeholder_governance_closed_tickets,
        aifhf.gtm_successful_compliance,
        aifhf.gtm_ticket_type,
        aifhf.gtm_stakeholder_ticket_type,
        aifhf.gtm_stakeholder_governance_team_level_compliance,
        aifhf.gtm_product_team,
        aifhf.gtm_release_type,
        aifhf.gtm_rollout_plan,
        aifhf.gtm_product_feature,
        prod_feat_details.product_team as product_feature_product_team,
        prod_feat_details.product_vertical as product_feature_product_vertical,
        prod_feat_details.product_manager as product_feature_product_manager,
        prod_feat_details.product_head as product_feature_product_head,
        prod_feat_details.product_director as product_feature_product_director,
        prod_feat_details.engineering_manager as product_feature_engineering_manager,
        prod_feat_details.engineering_director as product_feature_engineering_director,
        aifhf.gtm_this_ticket_is_related_to,
        aifhf.gtm_pmm,
        aifhf.gtm_product_director,
        aifhf.gtm_product_head,
        aifhf.gtm_product_ops_manager,
        aifhf.gtm_product_ops_gtm,
        aifhf.gtm_product_ops_pf,
        aifhf.gtm_product_data_analyst,
        aifhf.gtm_engineering_manager,
        aifhf.gtm_engineering_director,
        aifhf.gtm_lead_product_ops,
        aifhf.gtm_product_designer,
        aifhf.gtm_lead_designer,
        aifhf.gtm_design_director,
        aifhf.gtm_success_metric,
        aifhf.gtm_looker_metric,
        aifhf.gtm_success_status,
        aifhf.gtm_who_is_impacted_additional_details,
        aifhf.gtm_who_is_not_impacted,
        aifhf.gtm_rollout_plan_details,
        aifhf.gtm_confirm_if_any_implications_associated,
        aifhf.gtm_release_friendly_name,
        aifhf.customfield_10890_documentation_gtm,
        try_to_date(aifhf.gtm_comms_date_1) as gtm_comms_date_1,
        try_to_date(aifhf.gtm_comms_date_2) as gtm_comms_date_2,
        try_to_date(aifhf.gtm_comms_date_3) as gtm_comms_date_3,
        try_to_date(aifhf.gtm_comms_date_4) as gtm_comms_date_4,
        try_to_date(aifhf.gtm_comms_date_5) as gtm_comms_date_5,
        iff(aifhf.gtm_release_require_comms_to_be_sent = 'Yes', true, null) as gtm_release_require_comms_to_be_sent,
        aifhf.gtm_comms_notes,
        iff(aifhf.gtm_release_caused_by_compliance_reason = 'Yes', true, null) as gtm_release_caused_by_compliance_reason,
        aifhf.gtm_compliance_related_details,
        aifhf.gtm_release_impact_scale,
        aifhf.customfield_10820_gtm_release_figma_link,
        try_to_number(aifhf.number_of_questions_processed) as number_of_questions_processed,
        try_to_number(aifhf.number_of_questions_in_questionnaire) as number_of_questions_in_questionnaire,
        try_to_number(aifhf.customfield_15142_number_of_questions_escalated) as customfield_15142_number_of_questions_escalated,
        aifhf.customfield_14061_select_the_applicable_solution,
        aifhf.customfield_12850_sfdc_link,
        aifhf.customfield_21136_google_drive_link,
        aifhf.customfield_21137_skypher_link,
        try_to_number(aifhf.customfield_19518_monthly_automation_hours) as customfield_19518_monthly_automation_hours,
        aifhf.customfield_14454_operational_impact,
        aifhf.customfield_18561_mkt_client_change_log,
        iff(aifhf.customfield_19089_changes_add_remove_feature = 'Yes', true, null) as customfield_19089_changes_add_remove_feature,
        iff(aifhf.customfield_19157_user_impact_benefits = 'Yes', true, null) as customfield_19157_user_impact_benefits,
        iff(aifhf.customfield_19158_is_change_related_to_comp_legal_sec = 'Yes', true, null) as customfield_19158_is_change_related_to_comp_legal_sec,
        iff(aifhf.customfield_19159_change_affects_customer_data = 'Yes', true, null) as customfield_19159_change_affects_customer_data,
        iff(aifhf.customfield_19160_is_change_required_by_new_regulations = 'Yes', true, null)
            as customfield_19160_is_change_required_by_new_regulations,
        iff(aifhf.customfield_19161_will_customer_inaction_result_in_risks = 'Yes', true, null)
            as customfield_19161_will_customer_inaction_result_in_risks,
        iff(aifhf.customfield_19162_change_require_customer_action = 'Yes', true, null) as customfield_19162_change_require_customer_action,
        iff(aifhf.customfield_19163_changes_introduce_new_feature = 'Yes', true, null) as customfield_19163_changes_introduce_new_feature,
        iff(aifhf.customfield_19164_release_affects_pre_built = 'Yes', true, null) as customfield_19164_release_affects_pre_built,
        iff(aifhf.customfield_19165_requires_in_product_informational_content = 'Yes', true, null)
            as customfield_19165_requires_in_product_informational_content,
        iff(aifhf.customfield_19166_release_has_major_ux_changes = 'Yes', true, null) as customfield_19166_release_has_major_ux_changes,
        iff(aifhf.customfield_19167_release_is_revenue_generating = 'Yes', true, null) as customfield_19167_release_is_revenue_generating,
        iff(aifhf.customfield_19168_adds_new_earnings_information = 'Yes', true, null) as customfield_19168_adds_new_earnings_information,
        iff(aifhf.customfield_19169_add_items_for_you_today = 'Yes', true, null) as customfield_19169_add_items_for_you_today,
        iff(aifhf.customfield_19170_adopting_a_product_framework = 'Yes', true, null) as customfield_19170_adopting_a_product_framework,
        aifhf.customfield_19188_product_mkt_risk_score_tech,
        aifhf.customfield_19189_pmm_poc,
        aifhf.customfield_19190_additional_pmm_poc,
        try_to_number(replace(aifhf.customfield_20409_feature_adoption_baseline, '%', '')) as customfield_20409_feature_adoption_baseline,
        try_to_number(replace(aifhf.customfield_20410_feature_adoption_target, '%', '')) as customfield_20410_feature_adoption_target,

        --global_mobility_project
        aifhf.gm_contract_id,
        aifhf.gm_country,
        aifhf.gm_internal_visa,
        aifhf.gm_visa_issuance_date,
        aifhf.gm_visa_expiration_date,
        aifhf.gm_pa_fee_invoice_issued_date,
        aifhf.gm_dep_fee_invoice_issued_date,
        aifhf.gm_doc_fee_invoice_issued_date,
        aifhf.gm_cancellation_fee_invoice_issued_date,
        aifhf.gm_visa_type_array,
        aifhf.gm_request_type,
        aifhf.gm_request_subtype,
        aifhf.global_mobility_quarter,
        aifhf.global_mobility_work_type,
        aifhf.global_mobility_work_reason,
        aifhf.global_mobility_ticket_category,
        aifhf.global_mobility_team,
        aifhf.global_mobility_environment,

        --risk_reporting_project
        aifhf.rr_department,
        aifhf.rr_what_kind_of_op_risk,
        aifhf.rr_data_breach_has_occured,
        aifhf.rr_kind_of_third_party_risk,
        aifhf.rr_kind_of_tech_risk,
        aifhf.rr_kind_of_data_risk,
        aifhf.rr_kind_of_regulotaroy_risk,
        aifhf.rr_kind_of_data_breach,
        aifhf.rr_description_of_impact,
        aifhf.rr_usd_amount_financial_impact,
        aifhf.rr_number_of_users_affected,
        aifhf.rr_impact_type,
        aifhf.rr_risk_severity,
        aifhf.rr_risk_probability,
        aifhf.rr_actions_taken_to_remedy,
        aifhf.rr_describe_actions_taken,
        aifhf.rr_describe_planned_actions,
        aifhf.rr_final_risk_event_score,
        aifhf.rr_risk_manager_name,
        aifhf.rr_risk_owner_name,
        aifhf.rr_mass_terminations,
        aifhf.rr_risk_type,
        aifhf.rr_product_area,
        aifhf.rr_team,
        aifhf.rr_slack_channel,
        aifhf.rr_due_date,
        aifhf.customfield_13563_rr_proposed_due_date,
        aifhf.rr_number_of_due_date_extensions,
        aifhf.rr_score_accuracy,
        aifhf.rr_quality_of_context,
        aifhf.customfield_14922_risk_mitigation_summary,
        aifhf.trend_analysis_category,
        aifhf.customfield_15964_trend_analysis_category_tech,
        aifhf.customfield_16614_trend_analysis_category_checkboxes,
        aifhf.customfield_16615_trend_analysis_category_dropdown,
        aifhf.customfield_20673_risk_term,
        aifhf.customfield_18299_risk_category,
        aifhf.customfield_24006_event_taxonomy_l1,
        aifhf.customfield_24007_event_taxonomy_l2,
        aifhf.customfield_24008_cause_taxonomy_l1,
        aifhf.customfield_24009_cause_taxonomy_l2,
        aifhf.customfield_24010_impact_taxonomy_l1,
        aifhf.customfield_24011_impact_taxonony_l2,
        aifhf.customfield_24336_which_events_best_represent_this_risk,
        aifhf.customfield_24337_how_many_workers_affected_payroll,
        aifhf.customfield_24338_how_this_risk_impact_operations,
        aifhf.customfield_24339_potential_impact_of_this_risk,
        aifhf.customfield_24340_could_legal_audit_lead_to_penalties,
        aifhf.customfield_24341_legal_audit_affect_our_brand,
        aifhf.customfield_24342_scope_of_legal_audit,
        aifhf.customfield_24343_identify_impact,
        aifhf.customfield_24344_how_many_workers_affected_data,
        aifhf.customfield_24345_what_data_was_exposed,
        aifhf.customfield_24346_how_affect_brand_externally,
        aifhf.customfield_24347_data_breach_consequences,
        aifhf.customfield_24348_how_many_users_impacted,
        aifhf.customfield_24349_nature_of_the_activity,
        aifhf.customfield_24350_financial_impact,
        aifhf.customfield_24351_how_many_workers_impacted,
        aifhf.customfield_24352_financial_losses,
        aifhf.customfield_24353_disrupt_operations,
        aifhf.customfield_24354_damage_reputation,

        --automation_project
        aifhf.cxaa_request_type,
        aifhf.cxaa_root_cause,
        aifhf.cxaa_root_cause_comment,
        aifhf.cxaa_system,
        coalesce(
            aifhf.cxaa_system_ai_subcategory, aifhf.cxaa_system_jira_subcategory, aifhf.cxaa_system_slack_subcategory,
            aifhf.cxaa_system_zapier_subcategory, aifhf.cxaa_system_zendesk_subcategory
        ) as cxaa_system_subcategory,

        --cx enablement project
        coalesce(aifhf.cx_exnablement_pod_role_1, aifhf.cx_exnablement_pod_role_2) as cx_exnablement_pod_role,
        aifhf.cx_request_type_training,

        --product_feedback_project
        aifhf.pf_client,
        aifhf.pf_client_admin_link,
        aifhf.pf_client_tier,
        aifhf.pf_client_arr,
        aifhf.pf_churn_risk_score,
        aifhf.pf_churn_risk_justification,
        ijc_fields.pf_description,
        aifhf.pf_desired_solution,
        aifhf.pf_csm_priority_score,
        aifhf.pf_csm_priority_justification,
        aifhf.pf_product_vertical,
        aifhf.pf_business_unit,
        aifhf.pf_feature_location,
        aifhf.pf_possible_disadvantages,
        aifhf.pf_jira_zd_link,
        aifhf.pf_growth_opp,
        ijc_fields.pf_due_date,
        iff(ijc_fields.was_ever_on_the_roadmap_status = true and ijc_fields.pf_due_date::date < current_date(), true, null) as is_pf_accepted,
        aifhf.pf_timestamp,
        aifhf.pf_reporter_team,
        coalesce(aifhf.pf_product_team, aifhf.gtm_product_team) as pf_product_team,
        aifhf.pf_closed_lost_deal_link,
        aifhf.pf_product_roadmap_candidate_for,
        aifhf.pf_product_category,
        aifhf.pf_product_category_per_pm,
        aifhf.pf_product_subcategory_per_pm,
        aifhf.pf_exception_triggered,
        aifhf.pf_impact_calculation,
        aifhf.pf_cumulative_arr,
        aifhf.customfield_14652_pf_declining_reason,
        aifhf.customfield_15990_is_revenue_at_risk_feedback_or_escalation,
        aifhf.customfield_12995_current_workaround,
        aifhf.customfield_15127_count_votes,
        aifhf.customfield_15690_cumulative_count_of_votes,
        aifhf.customfield_14117_voters,
        aifhf.customfield_12811_supporting_link,
        iff(aifhf.customfield_15921_is_revenue_at_risk = 'Yes', true, null) as customfield_15921_is_revenue_at_risk,
        iff(aifhf.customfield_15922_is_the_order_form_signed = 'Yes', true, null) as customfield_15922_is_the_order_form_signed,
        try_to_number(aifhf.customfield_15923_of_revenue_at_risk_amount) as customfield_15923_of_revenue_at_risk_amount,
        try_to_date(aifhf.customfield_15924_od_revenue_at_risk_due_date) as customfield_15924_od_revenue_at_risk_due_date,
        aifhf.customfield_15925_pg_causing_revenue_at_risk,
        aifhf.customfield_15954_cal_revenue_at_risk,
        aifhf.customfield_15955_status_revenue_at_risk,
        aifhf.customfield_23249_do_you_know_pf_owner,
        aifhf.customfield_19254_success_plan_gsid,
        ijc_fields.pf_times_duedate_updated,
        try_to_number(aifhf.customfield_14780_count_assignee_change) as customfield_14780_count_assignee_change,

        --product_customer_interview_project
        aifhf.pci_interview_type,
        aifhf.pci_product_vertical,
        aifhf.pci_product_team_list,
        aifhf.pci_interview_insights,
        try_to_date(aifhf.pci_interview_date) as pci_interview_date,
        aifhf.pci_interview_recording_link,
        aifhf.pci_interview_outcome,
        aifhf.pci_client_name,
        aifhf.pci_worker_id,
        aifhf.pci_worker_name,
        aifhf.pci_comment1,
        aifhf.pci_comment2,
        aifhf.pci_comment3,
        aifhf.pci_comment4,
        aifhf.pci_comment5,
        aifhf.pci_url5,
        aifhf.pci_url4,
        aifhf.pci_url3,
        aifhf.pci_url2,
        aifhf.pci_url1,
        aifhf.pci_product_client_is_using,
        aifhf.pci_marketing_question_1,
        aifhf.pci_marketing_question_2,
        aifhf.pci_marketing_question_3,
        aifhf.pci_incentive_source,

        --ops_feedback_project
        aifhf.opsf_business_unit,
        aifhf.opsf_churn_risk_score,
        aifhf.opsf_type_of_issue,
        aifhf.opsf_issue_manager,
        aifhf.opsf_issue_owner,
        aifhf.opsf_program,
        aifhf.opsf_client_name,
        aifhf.opsf_customer_email,
        aifhf.opsf_client_segment,
        aifhf.opsf_issue_category,
        aifhf.opsf_arr,
        coalesce(
            try_to_number(aifhf.opsf_org_id),
            try_to_number(
                regexp_substr(aifhf.opsf_admin_org_link, 'organizations/([0-9]+)(/overview)?', 1, 1, '', 1)
            )
        ) as opsf_org_id,
        aifhf.opsf_admin_org_link,
        aom.user_name as opsf_account_owner_manager,
        aom.email as opsf_account_owner_email,
        aifhf.opsf_vitally_note_link,
        aifhf.opsf_escalation_outcome,
        aifhf.opsf_employee_full_name,
        aifhf.opsf_driver,
        try_to_number(aifhf.opsf_simplesat_id) as opsf_simplesat_id,
        try_to_number(aifhf.opsf_simplesat_survey_id) as opsf_simplesat_survey_id,
        aifhf.opsf_has_deel_credits_applied,
        aifhf.opsf_deel_credits_amount,
        aifhf.is_case_remediated,
        aifhf.if_not_remediated_explanation,
        iff(aifhf.is_cs_preventable = 'Yes', true, null) as is_cs_preventable,
        aifhf.client_sentiment,
        aifhf.steps_taken_to_mitigate,
        iff(aifhf.was_successful_upsell_or_cross_sell = 'Yes', true, null) as was_successful_upsell_or_cross_sell,
        aifhf.what_did_we_cross_sell,
        aifhf.reason_for_unsuccessful_upsell_or_cross_sell,
        try_to_number(aifhf.cross_sell_arr_added) as cross_sell_arr_added,
        aifhf.customfield_15156_operational_feedback_type,
        --ops_feedback_project --NPS
        aifhf.opsf_nps_issue_type,
        coalesce(aifhf.opsf_nps_score, aifhf.opsf_nps_rating) as opsf_nps_score,
        aifhf.opsf_nps_status,
        aifhf.opsf_nps_user_comment,
        aifhf.opsf_nps_user_turned_promoter,
        left(aifhf.is_opsf_nps_ai_response_related_to_phone_support, 1) as is_opsf_nps_ai_response_related_to_phone_support,
        aifhf.opsf_nps_first_call_result,
        aifhf.opsf_nps_first_email_result,
        aifhf.opsf_nps_second_call_result,
        aifhf.customfield_14572_ai_nps_case_summary,
        --ops_feedback_project -- Support Fast Lane
        aifhf.opsf_support_fast_lane_type,
        aifhf.opsf_support_fast_lane_reason,
        aifhf.opsf_support_fast_lane_request_type,
        aifhf.opsf_support_fast_lane_link,
        aifhf.opsf_support_fast_lane_customer_email,
        aifhf.opsf_support_fast_lane_awaiting_action_from,
        aifhf.opsf_support_fast_lane_decline_reason,
        aifhf.opsf_case_summary,
        aifhf.opsf_support_fast_lane_what_went_wrong,
        aifhf.opsf_support_fast_lane_rc_contributor,
        --ops_feedback_project -- GTM Fast Lane
        aifhf.opsf_gtm_fast_lane_customer_type,
        aifhf.opsf_gtm_fast_lane_question_topic,
        aifhf.opsf_gtm_fast_lane_salesforce_stage,
        --ops_feedback_project -- Company Trust
        aifhf.opsf_company_trust_status_category,
        try_to_date(aifhf.opsf_company_trust_customer_joined_date) as opsf_company_trust_customer_joined_date,
        aifhf.opsf_company_trust_escalation_topic,
        aifhf.opsf_company_trust_severity,
        aifhf.opsf_company_trust_rating,
        --ops_feedback_project -- OpsXQA
        aifhf.opsxqa_clear_explanation,
        aifhf.opsxqa_expectations,
        aifhf.opsxqa_empathy,
        aifhf.opsxqa_tone_of_voice,
        aifhf.opsxqa_record_keeping,
        aifhf.opsxqa_broken_process,
        aifhf.opsxqa_severity_impact,
        aifhf.opsxqa_remedial_action_required,
        aifhf.opsxqa_employee_profile,
        aifhf.opsxqa_completed_on_time,
        aifhf.opsxqa_activity_link,
        aifhf.opsxqa_activity_on_time,
        aifhf.opsxqa_activity_logged,
        aifhf.opsxqa_gp_pitched,
        aifhf.opsxqa_obm_deck_filled,
        aifhf.opsxqa_go_live_date_admin_date,
        aifhf.opsxqa_date_pushed_activity_logged,
        aifhf.opsxqa_submission_type,
        aifhf.opsxqa_free_form_question,
        (replace(aifhf.opsxqa_score, '%', '')::numeric / 100) as opsxqa_score,
        aifhf.opsxqa_client_id,
        aifhf.opsxqa_employee_id,
        --payroll_project
        aifhf.psd_payroll_root_cause,
        aifhf.psd_initial_ticket_quality,
        aifhf.payroll_product_area,
        aifhf.customfield_16649_deel_payroll_product_area,
        aifhf.customfield_16672_deel_payroll_product_line,
        aifhf.global_payroll_area,
        aifhf.global_payroll_urgency,
        aifhf.does_the_fix_require_deployment,
        aifhf.payroll_month,
        aifhf.payroll_year,
        aifhf.psd_quality_label_reason,
        aifhf.embedded_payroll_bugs_id_link,
        aifhf.embedded_payroll_bugs_cycle_date,
        aifhf.embedded_payroll_tax_form,
        aifhf.embedded_payroll_area,
        aifhf.closed_disposition,
        iff(aifhf.customfield_19968_payroll_cycle_blocked = 'Yes', true, null) as customfield_19968_payroll_cycle_blocked,
        regexp_substr(aifhf.customfield_16664_deel_payroll_cycle_id, '^[a-z0-9]{25,30}$') as customfield_16664_deel_payroll_cycle_id,
        --taxops
        aifhf.customfield_10117_root_cause,
        aifhf.customfield_17673_sub_root_cause,
        aifhf.customfield_10905_legal_entity,
        aifhf.customfield_11302_complexity,
        aifhf.customfield_14813_legal_entity_admin_url,
        aifhf.customfield_16667_deel_payroll_contract_oids,
        aifhf.customfield_16669_entity_id,
        aifhf.customfield_17013_cycle_type,
        aifhf.customfield_17142_correction_and_amendment_type,
        aifhf.customfield_17670_us_tax_jurisdiction,
        aifhf.customfield_17671_taxops_pending,
        aifhf.customfield_17672_taxops_tax_type,
        aifhf.customfield_17674_touch_point,
        aifhf.customfield_17675_what_was_missing,
        iff(aifhf.customfield_17676_access_to_reports = 'Yes', true, null) as customfield_17676_access_to_reports,
        iff(aifhf.customfield_17677_access_to_tools = 'Yes', true, null) as customfield_17677_access_to_tools,
        --gsc_project
        aifhf.gsc_okr_type,
        trim(aifhf.gsc_weekly_score, '%') as gsc_weekly_score,
        try_to_date(aifhf.gsc_weekly_score_week) as gsc_weekly_score_week,
        aifhf.gsc_expense_decision,
        aifhf.gsc_raised_by,
        aifhf.gsc_country,
        aifhf.gsc_channel_raised,
        aifhf.gsc_link_to_slack,
        aifhf.gsc_root_cause,
        aifhf.gsc_team_to_action,
        aifhf.gsc_status_of_the_request,
        aifhf.gsc_request_is_related_to,
        aifhf.gsc_volumes_to_be_processed,
        aifhf.gsc_contract_id,
        aifhf.gsc_peo_request_type,
        aifhf.gsc_peo_case_chosen,
        aifhf.gsc_quality_analyst,
        aifhf.gsc_team,
        aifhf.customfield_15077_gsc_qc_final_decision,
        aifhf.customfield_15078_gsc_process,
        aifhf.customfield_14900_gsc_rfp_root_cause,
        aifhf.customfield_15822_gsc_rfp_root_cause_2,
        aifhf.customfield_15823_gsc_rfp_root_cause_3,
        try_to_number(aifhf.customfield_11319_gsc_estimate_volumes_per_week_month) as customfield_11319_gsc_estimate_volumes_per_week_month,
        aifhf.customfield_11326_gsc_main_pocs_from_the_product_side,
        aifhf.customfield_11327_gsc_specific_country_is_impacted,
        try_to_number(aifhf.customfield_14746_gsc_total_time_saved_in_hours_per_month) as customfield_14746_gsc_total_time_saved_in_hours_per_month,
        try_to_date(aifhf.customfield_17710_requested_date_gsc_to_fill_in) as customfield_17710_requested_date_gsc_to_fill_in,
        try_to_date(aifhf.customfield_17711_launched_date_gsc_to_fill_in) as customfield_17711_launched_date_gsc_to_fill_in,
        aifhf.customfield_17712_slack_channel_gsc_to_fill_in,
        aifhf.customfield_17709_gsc_initiated_by,
        aifhf.customfield_17737_gsc_team_scope,
        iff(aifhf.customfield_18066_gsc_is_for_specific_client = 'Yes', true, false) as customfield_18066_gsc_is_for_specific_client,
        aifhf.customfield_18068_gsc_type_of_process,
        try_to_date(aifhf.gsc_peo_preferred_go_live_date) as gsc_peo_preferred_go_live_date,
        try_to_date(aifhf.gsc_peo_prospect_confirmation_date) as gsc_peo_prospect_confirmation_date,
        aifhf.customfield_19023_gsc_rfp_escalation_team,
        aifhf.customfield_14678_gsc_frequency,
        try_to_date(aifhf.customfield_15120_original_due_date) as customfield_15120_original_due_date,
        --GOISD_project
        trim(aifhf.goisd_additional_score_1, '%') as goisd_additional_score_1,
        trim(aifhf.goisd_additional_score_2, '%') as goisd_additional_score_2,
        aifhf.goisd_pto_start_date,
        aifhf.goisd_pto_end_date,
        aifhf.goisd_pto_days_requested,
        aifhf.goisd_pto_category,
        try_to_timestamp(aifhf.customfield_16884_start_date) as customfield_16884_start_date,
        try_to_timestamp(aifhf.customfield_16885_end_date) as customfield_16885_end_date,
        try_to_timestamp(aifhf.customfield_19977_event_time) as customfield_19977_event_time,
        aifhf.customfield_19954_manager,
        aifhf.customfield_19955_deduction_type,
        aifhf.customfield_19956_link_to_bug_outage,
        aifhf.customfield_19957_link_to_hofy_support_ticket,
        aifhf.customfield_19958_link_to_project_output,
        aifhf.customfield_19959_other_link,
        aifhf.customfield_19979_event_time_confirmation,
        aifhf.customfield_19978_deduction_claim_in_mins,
        aifhf.customfield_19960_onb_support_process_affected,
        aifhf.customfield_19971_deduction_details,
        aifhf.customfield_19970_team_impact,
        --eor_compliance_project
        aifhf.ec_legal_watch_team,
        aifhf.ec_kt_due_date,
        aifhf.ec_cfm_due_date,
        aifhf.ec_prm_due_date,
        aifhf.ec_legal_due_date,
        aifhf.ec_hrx_due_date,
        aifhf.ec_effective_date,
        aifhf.ec_what_is_the_update,
        aifhf.ec_what_should_we_do,
        aifhf.ec_what_is_the_source,
        aifhf.ec_checklist,
        aifhf.ec_product_line_affected,
        aifhf.ec_legal_responsible,
        aifhf.ec_hrx_responsible,
        aifhf.ec_prm_responsible,
        aifhf.ec_cfm_responsible,
        aifhf.ec_kt_responsible,
        aifhf.ec_bo_responsible,
        aifhf.ec_enablement_responsible,
        aifhf.ec_enablement_success_responsible,
        aifhf.ec_mobility_responsible,
        aifhf.ec_treasury_responsible,
        aifhf.list_of_impacted_users,
        aifhf.number_of_impacted_users,
        aifhf.ec_compliance_category_multi,
        aifhf.ec_compliance_category,
        aifhf.ec_compliance_announcement_date::date as ec_compliance_announcement_date,
        aifhf.ec_compliance_release_date::date as ec_compliance_release_date,
        aifhf.customfield_14552_compsd_team,
        --integrations_project
        aifhf.is_integration_request_new_or_existing,
        aifhf.integration_request_product,
        aifhf.integration_request_deel_hr,
        aifhf.integration_request_eor,
        aifhf.integration_request_gp,
        aifhf.integration_request_ic,
        aifhf.integration_request_peo,
        aifhf.integration_request_shield,

        -- cohd project
        aifhf.customfield_15061_deal_desk_order_form_creation,
        aifhf.customfield_15361_deal_desk_order_form_solved,
        aifhf.customfield_17175_deal_desk_order_form_category,
        aifhf.customfield_17208_deal_desk_cpq_category,
        aifhf.customfield_19057_cpq_sync_fail_reason,
        -- IMMESC Immigration/ IHI project
        aifhf.customfield_19947_client_name,
        aifhf.customfield_19948_case_link,
        aifhf.customfield_19949_country_of_employment,
        aifhf.customfield_19950_case_type,
        aifhf.customfield_19951_reason,
        aifhf.customfield_19952_source,
        aifhf.customfield_19953_organization_id,
        aifhf.customfield_19921_roi_result,
        aifhf.customfield_20640_blocked_reason,
        try_to_date(aifhf.customfield_10357_start_date) as customfield_10357_start_date,
        -----active_issue_field_history_fields
        aifhf.bug_discovered_on,
        aifhf.manual_redlines_ea_change_required,
        aifhf.assigned_region_legal,
        aifhf.all_countries,
        aifhf.is_customer_request,
        aifhf.ea_redlines,
        aifhf.has_code_changes,
        aifhf.oshd_tier,
        aifhf.product_team_owning_oshd_issue,
        aifhf.oshd_cause,
        aifhf.oshd_issue_sub_category,
        aifhf.oshd_notes,
        aifhf.sop_team,
        aifhf.sop_escalate_to,
        aifhf.is_this_for_eor_or_gp,
        case
            when aifhf.oshd_team_handling in ('Technical Operations') then 'Technical Operations Team'
            when aifhf.oshd_team_handling in ('FinTech Operations') then 'FinTech Operations Team'
            else aifhf.oshd_team_handling
        end as oshd_team_handling,
        aifhf.client_name_requester,
        aifhf.ticket_start_date,
        aifhf.impact_field,
        aifhf.target_kpi,
        aifhf.ticket_size,
        iff(aifhf.require_msa_negotiated_in_ms_word = 'Yes', true, false) as is_msa_negotiated_in_ms_word_required,
        case
            when
                coalesce(aifhf.legal_request_type, left(ilspr.issue_summary, (charindex(' - ', ilspr.issue_summary)) - 1)) in (
                    'Employment Agreements', 'Employment Agreements redlines'
                )
                then 'Employment Agreements'
            when
                coalesce(aifhf.legal_request_type, left(ilspr.issue_summary, (charindex(' - ', ilspr.issue_summary)) - 1)) in (
                    'Master Service Agreements (MSA)', 'MSA Redlines'
                )
                then 'Master Service Agreements (MSA)'
            when
                coalesce(aifhf.legal_request_type, left(ilspr.issue_summary, (charindex(' - ', ilspr.issue_summary)) - 1)) in (
                    'Contractor Agreements',
                    'Commercial Agreements',
                    'GDPR, Privacy and Compliance',
                    'Immigration and Mobility',
                    'Recruitment Agency Contracts',
                    'Other'
                )
                then aifhf.legal_request_type
            else ilspr.issue_type
        end as legal_request_type,
        iff(
            ilspr.project_key in ('OSHD', 'COHD', 'ENGESC'),
            coalesce(jgm.group_category, jgm2.group_category, jgm3.group_category, concat(ilspr.project_key, ' - Other')),
            'Other JIRA Projects'
        ) as group_category,
        aifhf.incorrectly_requested,
        aifhf.corresponding_type_of_this_request,
        aifhf.oshd_gap_type,
        coalesce(aifhf.oshd_is_bug, false) as oshd_is_bug,
        aifhf.team_owning_the_request,
        aifhf.vitally_id as deel_user_profile_id,
        aifhf.admin_link_to_the_profile,
        aifhf.oshd_request_type2,
        aifhf.withdrawal_currency,
        aifhf.eor_main_category,
        aifhf.what_is_lacking_escalation_reason,
        ijc_fields.what_is_lacking_author_name,
        aifhf.what_type_of_access_is_required,
        ijc_fields.what_type_of_access_is_required_author_name,
        aifhf.reasons_for_handover,
        ijc_fields.reasons_for_handover_author_name,
        aifhf.contractor_name,
        aifhf.amount_to_be_refunded,
        coalesce(substring(
            regexp_substr(aifhf.admin_contract_link, 'https://admin.deel.network/contracts\\W+\\w+'), len('https://admin.deel.network/contracts/') + 1
        ), aifhf.contract_oid) as contract_oid,
        aifhf.admin_contract_link,
        aifhf.customer_tier,
        aifhf.product_line_assignment,
        aifhf.was_this_false_alarm,
        aifhf.components_health,
        aifhf.des_figma_status,
        aifhf.des_deel_ui_status,
        aifhf.des_documentation_status,
        aifhf.escalation_onhold_on_other_team,
        aifhf.onhold_on_other_team,
        coalesce(aifhf.story_points, 1) as story_points,
        aifhf.issue_category,
        coalesce(aifhf.contractor_email1, aifhf.contractor_email2) as contractor_email,
        aifhf.clients_email,
        aifhf.withdrawal_provider,
        aifhf.zd_escalator,
        aifhf.zd_escalator_team,
        aifhf.zd_escalator_pod,
        aifhf.zd_escalator_age,
        aifhf.sla_target_end::timestamp as sla_target_end,
        aifhf.fincrime_type_of_review_requested,
        aifhf.fincrime_type_of_fraud_incident,
        aifhf.fincrime_accounts_count,
        aifhf.decline_reason,
        case
            when aifhf.employment_country = 'Cyprus - Affiliate' then 'Cyprus'
            when aifhf.employment_country = 'Czech Republic' then 'Czechia'
            when aifhf.employment_country = 'South Korea' then 'Korea, Republic of'
            when aifhf.employment_country = 'Taiwan' then 'Taiwan, Province of China'
            when aifhf.employment_country = 'United States of America' then 'United States'
            when aifhf.employment_country = 'Vietnam' then 'Viet Nam'
            else aifhf.employment_country
        end as employment_country,
        aifhf.oshd_country,
        aifhf.customer_size,
        aifhf.ec_team,
        aifhf.is_oshd_request_related_to_zd_ticket,
        aifhf.is_oshd_related_to_gp_onboarding_hris,
        aifhf.oshd_select_type_of_ticket,
        iff(aifhf.is_platform_generated = 'True', true, null) as is_platform_generated,
        aifhf.oshd_zendesk_root_cause,
        aifhf.cohd_region,
        aifhf.customfield_12636_reason_for_rejection,
        iff(aifhf.is_legal_local_franchise_registration_required = 'Yes', true, null) as is_legal_local_franchise_registration_required,
        iff(aifhf.is_legal_payroll_registration_required = 'Yes', true, null) as is_legal_payroll_registration_required,
        lower(aifhf.customfield_14447_is_client_in_onboarding)::boolean as customfield_14447_is_client_in_onboarding,

        -- deel_ops_issue_log_project risk
        aifhf.is_question_raised_in_accordance_to_gtm_fast_lane_criteria,
        aifhf.is_answer_to_the_request_available_in_open_deel,
        try_to_timestamp_tz(aifhf.customfield_18154_sla_due_date || ' +00:00', 'DD/MM/YYYY HH24:MI TZH:TZM') as customfield_18154_sla_due_date,
        aifhf.customfield_15068_status,
        aifhf.customfield_15069_poc,
        aifhf.customfield_15070_metric,
        aifhf.customfield_15072_mitigating_actions,
        aifhf.customfield_15073_metric_name,
        aifhf.customfield_15074_dashboard_link,
        aifhf.customfield_15080_issue_resolution_comment,
        aifhf.customfield_15726_competitor_escalation_outcome,
        aifhf.customfield_15624_contracts_products_consolidated,
        try_to_number(aifhf.customfield_15625_total_number_of_contracts_at_stake) as customfield_15625_total_number_of_contracts_at_stake,
        aifhf.customfield_15626_total_arr_value_of_upsell_cross_sell,
        try_to_date(aifhf.customfield_15627_follow_up_reminder_date) as customfield_15627_follow_up_reminder_date,
        aifhf.customfield_15628_reason_for_loss,
        aifhf.customfield_15756_describe_reason_for_loss,
        aifhf.customfield_16746_onboarding_success_plan_name,
        aifhf.customfield_16747_onboarding_success_plan_type,
        coalesce(aifhf.customfield_16748_onboarding_delay_category, aifhf.customfield_16846_onboarding_delay_category)
            as customfield_16846_16748_onboarding_delay_category,
        try_to_date(aifhf.customfield_16749_onboarding_old_go_live_date) as customfield_16749_onboarding_old_go_live_date,
        try_to_date(aifhf.customfield_16750_onboarding_new_go_live_date) as customfield_16750_onboarding_new_go_live_date,
        aifhf.customfield_16779_onboarding_delay_summary,
        aifhf.customfield_16780_onboarding_is_delay_category_confirmed,
        aifhf.customfield_16781_onboarding_is_delay_preventable_by_obm,
        aifhf.customfield_16782_onboarding_delay_preventable_clarification,
        aifhf.customfield_16783_link_to_onboarding_escalation,
        try_to_number(aifhf.customfield_16784_onboarding_escalation_qa_final_score) as customfield_16784_onboarding_escalation_qa_final_score,
        aifhf.customfield_16812_onboarding_timeline_update_type,
        aifhf.customfield_16944_onboarding_escalations_category,
        aifhf.customfield_14897_product_vertical_system,
        aifhf.customfield_21069_root_cause,
        aifhf.customfield_21071_solution_category,
        aifhf.customfield_21072_proposed_improvements,

        -----data_team_project
        aifhf.data_action_taken,
        aifhf.data_stakeholder_team,
        aifhf.customfield_10734_department_dtsd,
        ijc_fields.timespent_on_ticket,

        -----GPKTLO_project
        aifhf.issue_urgency,

        ---SENTRY Project
        aifhf.customfield_14963_sentry_project_type,
        aifhf.customfield_15041_sentry_environment,
        aifhf.customfield_14965_15044__sentry_code_owner,
        aifhf.customfield_14925_sentry_issue_link,
        aifhf.customfield_14970_sentry_datadog_link,
        aifhf.customfield_17014_sentry_issue_type,

        --AUTOMATION PROJECT
        aifhf.customfield_10018_parent_link,
        aifhf.customfield_15161_request_from_which_team,
        aifhf.customfield_15162_complexity,
        try_to_timestamp_tz(aifhf.customfield_18104_expected_completion_date) as customfield_18104_expected_completion_date,
        aifhf.customfield_18105_slack_message_url,
        aifhf.customfield_18108_process_type,
        aifhf.customfield_18137_automation_explanation,
        aifhf.customfield_18139_zapier_flow_url,
        aifhf.customfield_18140_google_sheet_url,
        aifhf.customfield_18141_looker_url,
        aifhf.customfield_18142_other_url,
        aifhf.customfield_18152_time_required_before_automation,
        aifhf.customfield_18153_time_required_after_automation,

        ---Other projects
        aifhf.all_countries_multiselect,
        aifhf.all_countries_multiselect_1,
        aifhf.all_countries_multiselect_2,
        aifhf.all_countries_multiselect_3,
        aifhf.all_states_multiselect_1,
        aifhf.all_states_multiselect_2,
        aifhf.embedded_payroll_root_cause,
        aifhf.customfield_14730_employer_registration_of_a_client_entity,
        aifhf.customfield_18860_is_it_okr_related,
        aifhf.customfield_11224_customer_type,
        aifhf.customfield_11219_mass_comm_reason,
        iff(aifhf.customfield_19455_is_compliance_update_related = 'Yes', true, null) as customfield_19455_is_compliance_update_related,

        --PEO fields
        aifhf.customfield_11252_domain,

        --Payroll success project
        aifhf.customfield_20277_product_line,
        aifhf.customfield_20279_responsible_team,
        aifhf.customfield_20280_hours_saved,
        aifhf.customfield_20281_gap,

        --PEOPLE fields - IPO/HCP
        aifhf.customfield_13386_reason_for_role,
        aifhf.customfield_18037_org_department_peop,
        aifhf.customfield_18040_country_peop,
        aifhf.customfield_18042_department_head_peop,
        aifhf.customfield_18064_region_peop,
        aifhf.customfield_18072_hrbp_job_title_peop,
        aifhf.customfield_18171_payroll_country_peop,
        aifhf.customfield_18172_payroll_region_peop,
        aifhf.customfield_18173_payroll_subregion_peop,
        aifhf.customfield_18174_payroll_entity_peop,
        aifhf.customfield_18062_hrbp_org_department_peop,

        -----issue_field_history_fields
        ijc_fields.first_assigned_at,
        ijc_fields.was_ever_onhold_on_3rd_party,

        -----int_jira_changelogs_fields
        ijc_fields.escalated_status_update as was_escalated,
        ijc_fields.escalated_status_update_at as was_escalated_at,
        ijc_fields.times_reopened,
        ijc_fields.was_ever_on_3rd_party_enquiry_status,
        ijc_fields.last_field_update_date,
        coalesce(ijc_fields.number_of_total_assignees, 0) as number_of_total_assignees,
        coalesce(ijc_fields.number_of_total_escalated_to, 0) as number_of_total_escalated_to,
        coalesce(ijc_fields.number_of_distinct_assignees, 0) as number_of_distinct_assignees,
        coalesce(ijc_fields.number_of_distinct_escalated_to, 0) as number_of_distinct_escalated_to,
        iff(ijc_fields.team_handling in ('DEV', 'Infra', 'Admin Team'), 'DEV', ijc_fields.team_handling) as team_handling,
        coalesce(ijc_fields.high_value, epic_fs.high_value) as high_value,
        ijc_fields.escalated_to,
        ijc_fields.first_status_update_at,
        ijc_fields.first_status_update,
        ijc_fields.first_status_updated_by_user,
        ijc_fields.last_status_updated_by_user,
        ilspr.first_sprint_added_time,

        --Labels/Tags
        ilspr.labels_array,
        iff(ilspr.labels_array::text ilike '%escalated-l3%', true, false) as is_l3_escalated,
        iff(ilspr.labels_array::text ilike '%escalated-engineering%', true, null) as label_was_escalated_to_engineering,
        iff(ilspr.labels_array::text ilike '%escalated-fintech-ops%', true, null) as label_was_escalated_to_fintechops,
        iff(ilspr.labels_array::text ilike '%escalated-tech-ops%', true, null) as label_was_escalated_to_techops,
        iff(ilspr.labels_array::text ilike '%not-worked-by-gsc%', true, null) as label_was_not_worked_by_gsc,
        iff(ilspr.labels_array::text ilike '%Declined%', true, null) as label_was_declined,
        iff(ilspr.labels_array::text ilike '%re-opened%', true, null) as label_was_reopened,

        -- custom ops categories
        case
            when ilspr.issue_type = 'FinTech - FinCrime Reviews SOP' then 'SOP'
            when
                ilspr.issue_type = 'FinTech - FinCrime - Reviews'
                and ilspr.labels_array::text ilike '%fincrime_sanctions_hit%' then 'Sanctions'
            when
                ilspr.issue_type = 'FinTech - FinCrime - Reviews'
                and ilspr.labels_array::text ilike '%fincrime_pep_review%' then 'PEP'
            when
                ilspr.issue_type = 'FinTech - FinCrime - Reviews'
                and ilspr.labels_array::text ilike '%fincrime_general_cdd1%' then 'CDD1'
            when
                ilspr.issue_type = 'FinTech - FinCrime - Reviews'
                and ilspr.labels_array::text ilike '%fincrime_general_cdd2%' then 'CDD2'
            when
                aifhf.fincrime_type_of_review_requested = 'First-Time Invoices (Compliance Team Review)'
                and ilspr.project_key = 'FNCRM' then 'FTI'
            when ilspr.labels_array::text ilike '%fincrime_adverse_media%' then 'Adverse Media'
            when
                ilspr.issue_type = 'FinTech - FinCrime - Fraud Incidents'
                and ilspr.project_key = 'FNCRM' then 'Fraud Incident Investigation'
            when
                ilspr.issue_type = 'FinTech - FinCrime - Reviews - Internal Only'
                and ilspr.labels_array::text ilike '%fincrime_payment_review%' then 'Payment Review'
            when
                ilspr.issue_type = 'FinTech - FinCrime - 2FA Reset'
                and ilspr.project_key = 'OSHD' then '2FA Reset'
            when
                ilspr.issue_type = 'FinCrime Data Review Request'
                and ilspr.project_key = 'OSHD' then 'Data Review Request'
            when
                ilspr.issue_type = 'Fintech - FinCrime EOR Entity Assignment'
                and ilspr.project_key = 'OSHD' then 'EOR Entity Assignment'
            when
                ilspr.issue_type = 'Vendor Approval'
                and ilspr.project_key = 'FNCRM' then 'Vendor Approval - Due Diligence'
            when
                ilspr.issue_type = 'FinTech - FinCrime - Incident Escalation to BSA/AML Officer'
                then 'BSA/AML Escalations'
        end as custom_fincrime_ops_case_category,
        case
            when ilspr.project_key = 'GSC' and ilspr.issue_type = 'Triage flow tracking'
                then 'Triage'
            when
                ilspr.issue_type in (
                    'Admin Contract Manual Upload',
                    'RevOps - Deal Desk Requests',
                    'RevOps - Existing Business Management Fee Changes',
                    'GSC - Escalations',
                    'RevOps - EOR Offboarding Fees / Set Up Fee Waiver'
                )
                and ilspr.created_at < '2025-06-01' -- from June onwards this has been moved to WB
                then 'Deal Desk'
            when
                ilspr.issue_type = 'Ask a question' and aifhf.oshd_request_type2 in ('Other', 'Ask a Question to Deal Desk')
                and ilspr.created_at < '2025-06-01' -- from June onwards this has been moved to WB
                then 'Deal Desk'
            when
                ilspr.project_key = 'RSD'
                and ilspr.issue_type = 'RFP'
                and aifhf.oshd_request_type2 != 'RFP Escalation'
                and not array_contains('rfp_productivity'::variant, ilspr.labels_array)
                and not array_contains('paygroup'::variant, ilspr.labels_array)
                and not array_contains('declined'::variant, ilspr.labels_array)
                and not array_contains('not-worked-by-gsc'::variant, ilspr.labels_array)
                then 'RFP'
        end as custom_gsc_ops_case_category,
        case
            when
                (ilspr.issue_type = 'Legal - EA/Redline' or aifhf.oshd_request_type2 in ('EA Redlines', 'EA Redlines - HRX'))
                and aifhf.sop_team = 'HR Experience'
                then 'Redline Request'
            when coalesce(assignee_org.department, '') != 'COGS - HR Experience'
                then null
            when aifhf.oshd_request_type2 in ('Pending Information', 'HRX Expedite') and ilspr.status_name != 'Declined'
                then 'Internal Requests'
            when ilspr.project_key = 'COMPSD' and ilspr.status_name != 'Rejected'
                then 'Compliance'
            when ilspr.issue_type in ('HRX SWAT') and ilspr.status_name != 'Rejected'
                then 'SWAT'
            when ilspr.project_key = 'BEX' and ilspr.status_name != 'Not Applicable'
                then 'Benefit Launches and Renewals'
            when ilspr.project_key = 'COHD' and aifhf.oshd_request_type2 = 'Verification Letters'
                then 'Verification Letters'
        end as custom_hrx_ops_case_category,
        linked_if.caused_by_issue_financial_implications,
        iff(linked_if.caused_by_issue_ids = [], null, linked_if.caused_by_issue_ids) as caused_by_issue_ids,
        iff(linked_if.caused_by_issue_keys = [], null, linked_if.caused_by_issue_keys) as caused_by_issue_keys,
        iff(linked_if.caused_by_issue_statuses = [], null, linked_if.caused_by_issue_statuses) as caused_by_issue_statuses,
        linked_if.count_linked_hoesd_issues,
        linked_if.has_linked_hoesd_issues,
        linked_if.has_linked_dr_issues,
        pcifs.ct_child_issues,
        pcifs.ct_closed_child_issues,
        pcifs.epic_child_earliest_start_date,
        pcifs.epic_child_latest_end_date,
        slast.sla_starting_timer,
        slast.sla_starting_timer_category,
        frtime.first_response_time,
        coalesce(frtime.number_of_comments, 0) as number_of_comments,
        last_comment.last_comment_date,
        coalesce(
            epic_fs.epic_value_name,
            epic_fs.epic_parent_id_issue_summary,
            epic_fs.epic_name
        ) as epic_name,
        coalesce(
            epic_fs.epic_value_issue_id,
            epic_fs.epic_parent_id_issue_id,
            epic_fs.epic_issue_id_direct
        ) as epic_issue_id,
        coalesce(
            epic_fs.epic_value_key,
            epic_fs.epic_parent_id_issue_key,
            epic_fs.epic_key
        ) as epic_key,
        coalesce(
            epic_fs.top_epic_name,
            epic_fs.epic_name,
            epic_fs.epic_value_name,
            ilspr.issue_summary
        ) as top_epic_name,
        coalesce(
            epic_fs.top_epic_issue_id,
            epic_fs.epic_issue_id,
            epic_fs.epic_value_issue_id
        ) as top_epic_issue_id,
        coalesce(
            epic_fs.top_epic_key,
            epic_fs.epic_key,
            epic_fs.epic_value_key,
            ilspr.issue_key
        ) as top_epic_key,
        case
            when ilspr.project_name in ('Contracts') and ilspr.issue_type = 'Bug'
                then 'Contracts'
            when ilspr.project_name in ('Product-EOR', 'PRODUCT-EOR', 'EOR-Employee App', 'EOR Service Desk') and ilspr.issue_type = 'Bug'
                then 'EOR'
            when ilspr.project_name in ('Admin Dashboard') and ilspr.issue_type = 'Bug'
                then 'Admin'
            when ilspr.project_name in ('Product-Integrations') and ilspr.issue_type = 'Bug'
                then 'Integrations'
            when ilspr.project_name in ('Payments') and ilspr.issue_type = 'Bug'
                then 'Payments'
            when ilspr.project_name in ('CS-DEV') and ijc_fields.team_handling = 'Contract Team' and ijc_fields.escalated_status_update = 'Escalated'
                then 'CS-DEV Contracts'
            when ilspr.project_name in ('CS-DEV') and ijc_fields.team_handling = 'EOR Team' and ijc_fields.escalated_status_update = 'Escalated'
                then 'CS-DEV EOR'
            when ilspr.project_name in ('CS-DEV') and ijc_fields.team_handling = 'Admin Team' and ijc_fields.escalated_status_update = 'Escalated'
                then 'CS-DEV Admin'
            when
                ilspr.project_name in ('CS-DEV')
                and ijc_fields.team_handling = 'Integrations Team'
                and ijc_fields.escalated_status_update = 'Escalated'
                then 'CS-DEV Integrations'
            when ilspr.project_name in ('CS-DEV') and ijc_fields.team_handling = 'Payments Team' and ijc_fields.escalated_status_update = 'Escalated'
                then 'CS-DEV Payments'
        end as product_bug_type, --is this one still used?
        case
            when
                ilspr.project_name in ('CS-DEV', 'OSHD')
                and ilspr.issue_type in ('Bug', 'TechOps - Product Bug Reporting & Technical Operations Request', 'Fintech Service Desk')
                and aifhf.has_code_changes = 1
                then 'CS Production Bug'
        --else null
        end as production_bug, --is this one still used?
        case
            when
                ilspr.project_key in ('OSHD', 'COHD')
                and (coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%TechOps%')
                and (coalesce(ilspr.issue_type, aifhf.oshd_request_type2) not in ('TechOps - Deposit Refunds'))
                then 'TechOps - Product Bug Reporting & Technical Operations Request'
            when ilspr.project_key in ('OSHD', 'COHD') and (coalesce(ilspr.issue_type, aifhf.oshd_request_type2) like any ('%EX%', '%HRX%'))
                then 'Employee Experience Service Desk'
            when
                ilspr.project_key in ('OSHD', 'COHD')
                and (
                    coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Fintech%'
                    and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) not ilike '%FinTech - FinCrime%'
                )
                then 'Fintech Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%FinTech - FinCrime%'
                then 'FinCrime Service Desk'
            when
                ilspr.project_key in ('OSHD', 'COHD')
                and (
                    coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Core Operations%'
                    or ilspr.issue_type in ('TechOps - Deposit Refunds')
                )
                then 'Core Operations Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Expansion Operations%'
                then 'Expansion Operations Service Desk'
            when
                ilspr.project_key in ('OSHD', 'COHD')
                and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Legal - %'
                and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) != 'Legal - GDPR, Privacy and Compliance'
                then 'Legal Service Desk'
            when
                ilspr.project_key in ('OSHD', 'COHD')
                and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) = 'Legal - GDPR, Privacy and Compliance'
                then 'Data Privacy Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Immigration and Mobility%'
                then 'Immigration and Mobility Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) = 'Mobility Sales'
                then 'Mobility Sales Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Customer Success %'
                then 'Customer Success Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Finance %'
                then 'Finance Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%RevOps - %'
                then 'RevOps Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Legal Corp - %'
                then 'Legal Corp Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) = 'Credit Control - Credit Control'
                then 'Credit Control Service Desk'
        end as ops_service_help_desk_subgroup,
        case
            when ilspr.issue_type = 'Legal - EA/Redline' and ilspr.reporter_name = 'Jira Admin' then 'on_platform'
            when ilspr.issue_type = 'Legal - EA/Redline' and ijc_fields.first_status_updated_by_user in ('Jira Admin', 'Automation for Jira')
                then 'on_platform'
            when
                ilspr.issue_type = 'Legal - EA/Redline'
                and (aifhf.manual_redlines_ea_change_required = 'Yes' or aifhf.manual_redlines_ea_change_required is null)
                then 'off_platform'
            when aifhf.ea_redlines = 'Yes' then 'off_platform'
        end as redlining_type,
        case
            when
                ilspr.issue_type = 'Legal - EA/Redline'
                and ilspr.reporter_name != 'Jira Admin'
                and aifhf.manual_redlines_ea_change_required = 'Yes'
                and aifhf.team_owning_the_request = 'HR Experience'
                then 'Level 3 - Escalated to HRX'
            when
                ilspr.issue_type = 'Legal - EA/Redline' and ilspr.reporter_name != 'Jira Admin' and aifhf.manual_redlines_ea_change_required = 'Yes'
                then 'Level 2 - EA change required'
            when ilspr.issue_type = 'Legal - EA/Redline' and ilspr.reporter_name != 'Jira Admin' then 'Level 1 - Manual redline request'
        end as off_platform_redlining_level,
        case
            --when oid.organization_id is not null then oid.organization_id
            when ilspr.issue_description not ilike '%admin.deel.training%' and ilspr.labels_array::text ilike '%Redlining%'
                then
                    substring(
                        regexp_substr(ilspr.issue_description, 'https://admin.deel.network/organizations\\W+\\w+'),
                        len('https://admin.deel.network/organizations/') + 1
                    )
        end as ea_redlining_organization_id,
        case
            --when coid.contract_oid is not null then coid.contract_oid
            when ilspr.issue_description not ilike '%admin.deel.training%' and ilspr.labels_array::text ilike '%Redlining%'
                then
                    substring(
                        regexp_substr(ilspr.issue_description, 'https://admin.deel.network/contracts\\W+\\w+'),
                        len('https://admin.deel.network/contracts/') + 1
                    )
        end as ea_redlining_contract_oid,
        aifhf.manual_long_process_category


    from
        issue as ilspr
        left join active_issue_field_history_fields as aifhf
            on ilspr.issue_id = aifhf.issue_id
        left join int_jira_changelogs_fields as ijc_fields
            on ilspr.issue_id = ijc_fields.issue_id
        left join linked_issues_fields as linked_if
            on ilspr.issue_id = linked_if.issue_id
        left join parent_child_issues_fields as pcifs
            on ilspr.issue_id = pcifs.parent_id
        left join epics_fields as epic_fs
            on ilspr.issue_id = epic_fs.epic_issue_id
        left join first_response_time as frtime
            on ilspr.issue_id = frtime.issue_id
        left join last_comment as last_comment
            on ilspr.issue_id = last_comment.issue_id
        left join sla_starting_timer as slast
            on ilspr.issue_id = slast.issue_id
        left join jira_user as aom
            on aifhf.opsf_account_owner_manager = aom.id
        left join resolved_date as resolved
            on ilspr.issue_id = resolved.issue_id
        left join csat_agent as csat
            on ilspr.issue_id = csat.issue_id
        left join jira_groups_mapping as jgm
            on
                aifhf.team_owning_the_request = jgm.field_value
                and jgm.field_name = 'team_owning_the_request'
        left join jira_groups_mapping as jgm2
            on
                aifhf.sop_team = jgm2.field_value
                and jgm2.field_name = 'sop_team'
        left join jira_groups_mapping as jgm3
            on
                ilspr.custom_issue_type = jgm3.field_value
                and jgm3.field_name = 'transformed_issue_type'
        left join deel_org_chart as assignee_org
            on ilspr.assignee_email = assignee_org.deel_work_email
        left join gtm_product_feature_details as prod_feat_details
            on
                aifhf.gtm_product_feature = prod_feat_details.product_feature_list
                and prod_feat_details.row_rank = 1


)

select final.* rename resolved_at_coalesce as resolved_at
from final
