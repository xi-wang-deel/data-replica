{{ config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
) }}

{% set custom_field_id_list = ('customfield_12417', 'customfield_10777', 'customfield_12443', 'customfield_10627', 'customfield_11213', 'customfield_12413', 'customfield_10779', 'customfield_10883', 'customfield_10980', 'customfield_10460', 'customfield_10461', 'customfield_10463', 'customfield_10675', 'customfield_10441', 'customfield_10788', 'customfield_10787', 'customfield_10438', 'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10454', 'customfield_10615', 'customfield_12456', 'customfield_10937', 'customfield_10611', 'customfield_10010', 'customfield_12657', 'customfield_12656') %}


with active_issue_field_history as ( -- noqa: PRS
    select *
    from {{ ref('stg_jira_deel__issue_field_history') }} -- noqa: PRS
    where field_id in {{ custom_field_id_list }}
    and is_active = true
),

int_jira_changelogs_fields as (
    select
        ijc.issue_id,
        min(iff(ijc.field_name = 'Main-category - Payments', ijc.field_option_name, null)) as main_category__payments,
        min(iff(ijc.field_name = 'Team Handling', ijc.field_option_name, null)) as team_handling,
        min(iff(ijc.field_name = 'Team  Handling', ijc.field_option_name, null)) as team__handling,
        min(iff(ijc.field_name = 'Team Handling', ijc.field_option_name, null)) as team_handling_last_update_at,
        min(iff(ijc.field_name = 'Team  Handling', ijc.field_option_name, null)) as team__handling_last_update_at
    from {{ ref('int_jira_changelogs') }} as ijc
    where ijc.field_name in ('Main-category - Payments', 'Team Handling', 'Team  Handling', 'Team Handling', 'Team  Handling')
        and ijc.update_is_active = 'TRUE'
        and ijc.field_option_name is not null
    group by 1
),

field_option as (
    select *
    from {{ ref('stg_jira_deel__field_option') }}
),

issue as (
    select
        issue_id,
        key,
        issue_type,
        project
    from {{ ref('stg_jira_deel__issue') }}
    where _fivetran_deleted = false
),

project as (
    select *
    from {{ ref('stg_jira_deel__project') }}
),

issue_type as (
    select *
    from {{ ref('stg_jira_deel__issue_type') }}
),

issue_domain as (
    select
        ifh.issue_id,
        fo.field_option_name as issue_domain
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_12417')
        and ifh.value is not null
),

sop_l2_escalation_subcategory as (
    select
        ifh.issue_id,
        fo.field_option_name as l2_and_l3_main_or_sub_category
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10777', 'customfield_12443', 'customfield_10627', 'customfield_11213', 'customfield_12413', 'customfield_10779', 'customfield_10883', 'customfield_10980', 'customfield_10460', 'customfield_10461', 'customfield_10463', 'customfield_10675', 'customfield_10441', 'customfield_10788', 'customfield_10787', 'customfield_10438', 'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10454', 'customfield_10615', 'customfield_12456', 'customfield_10937', 'customfield_10611')
    qualify row_number() over(partition by ifh.issue_id order by ifh.field_updated_at) = 1 --supposed to be only 1 field per new SOP, but need to qualify to prevent failure for past tickets
),

issues as (
    select
        ji.issue_id,
        ji.key as issue_key,
        pr.key as project_key,
        it.issue_type,
        ido.issue_domain,
        l2sub.l2_and_l3_main_or_sub_category

    from -- noqa: PRS
        issue as ji
        left join project as pr
            on pr.id = ji.project
        left join issue_type as it
            on it.id = ji.issue_type
        left join issue_domain as ido
            on ji.issue_id = ido.issue_id
        left join sop_l2_escalation_subcategory as l2sub
            on l2sub.issue_id = ji.issue_id
    where pr.key = 'OSHD'
),

active_issue_field_history_fields as ( --active_issue_field_history
    select
        ifh.issue_id,
        min(iff(ifh.field_id = 'customfield_10010', ifh.value, null)) as oshd_request_type2,
        min(iff(ifh.field_id = 'customfield_12657', fo.field_option_name, null)) as sop_team,
        min(iff(ifh.field_id = 'customfield_12656', fo.field_option_name, null)) as sop_escalate_to

    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    and ifh.field_id in ('customfield_10010', 'customfield_12657', 'customfield_12656')
    and ifh.value is not null
    group by 1
),
------------------------------------- reviewed_line reference
payments_oshd_tier as (
    select
        th.issue_id,
        -- Based on the below logic, a ticket can be both in Tier 2 & 3 at the same time.
        -- The precedence here should be on basis of which team updated the issue last.
        -- As a result, a ticket can swing back-and-forth between being in Tier 2 and 3.
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                coalesce(
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Payments Team' then 'Tier 3' end,
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team__handling = 'Payments Engineering Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team_handling = 'Payments Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling in ('Payments Engineering Team', 'Contracts Engineering Team', 'EOR Engineering Team', 'Integrations Engineering Team', 'Onboarding Engineering Team', 'Platform Engineering Team') then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling = 'Payments Engineering Team' and th.team_handling = 'Payments Team' then 'Tier 3' end,
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team__handling = 'Payments Engineering Team' and th.team_handling = 'Payments Team' then 'Tier 3' end
                    )
            else
                -- TIER 2 definitions:
                coalesce(
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'New Escalation', 'Subtask') and th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team', 'Cards Operations Team') then 'Tier 2' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling is null and th.team_handling in ('Fintech Ops', 'Technical Operations') then 'Tier 2' end,
                    case when i.issue_type in ('New Escalation', 'TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Fintech Ops' then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Payments Team' then 'Tier 3' end,
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team__handling = 'Payments Engineering Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team_handling = 'Payments Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling in ('Payments Engineering Team', 'Contracts Engineering Team', 'EOR Engineering Team', 'Integrations Engineering Team', 'Onboarding Engineering Team', 'Platform Engineering Team') then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling = 'Payments Engineering Team' and th.team_handling = 'Payments Team' then 'Tier 3' end,
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team__handling = 'Payments Engineering Team' and th.team_handling = 'Payments Team' then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Payments Team' then 'Tier 3' end,
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team__handling = 'Payments Engineering Team' then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team_handling = 'Payments Team' then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling in ('Payments Engineering Team', 'Contracts Engineering Team', 'EOR Engineering Team', 'Integrations Engineering Team', 'Onboarding Engineering Team', 'Platform Engineering Team') then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling = 'Payments Engineering Team' and th.team_handling = 'Payments Team' then 'Tier 3' end,
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team__handling = 'Payments Engineering Team' and th.team_handling = 'Payments Team' then 'Tier 3' end,
                -- TIER 2 definitions:
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'New Escalation', 'Subtask') and th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team', 'Cards Operations Team') then 'Tier 2' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling is null and th.team_handling in ('Fintech Ops', 'Technical Operations') then 'Tier 2' end,
                case when i.issue_type in ('New Escalation', 'TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Fintech Ops' then 'Tier 2' end
            )
        end as payments_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on th.issue_id = i.issue_id
),

payin_oshd_tier as (
    select
        th.issue_id,
        case when (
                (issue_type in ('FinTech - Invoices', 'FinTech - Fraudulent Contractor Invoice Reversal')
                    AND (th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team')
                        OR th.team_handling in ('Fintech Ops', 'Technical Operations')))
                    OR
                (issue_type in ('TechOps - Contracts','TechOps - Invoices','TechOps - Deposit Refunds','TechOps - EOR','TechOps - Other')
                    AND (th.team__handling in ('Cards Operations Team', 'FinTech Operations Team', 'Payments Operations Team')
                        OR th.team_handling in ('Fintech Ops')))
                    OR
                (issue_type = 'TechOps - Payments'
                    AND th.main_category__payments in ('Client Invoices & Payment')
                    AND (th.team_handling in ('Technical Operations', 'Fintech Ops')))
                    )
            then 'Tier 2' end as payin_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on th.issue_id = i.issue_id
),

payout_oshd_tier as (
    select
        th.issue_id,
        case when (
                (issue_type in ('FinTech - EOR Payments', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others')
                    AND (th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team', 'Cards Operations Team')
                        OR th.team_handling in ('Fintech Ops', 'Technical Operations')))
                    OR
                (issue_type = 'TechOps - Payments'
                    AND th.main_category__payments in ('Contractor Withdrawals', 'EOR Payments')
                    AND (th.team_handling in ('Technical Operations', 'Fintech Ops')))
                    )
            then 'Tier 2' end as payout_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on th.issue_id = i.issue_id
),

updated_oshd_tiers as (
    select
        i.issue_id,

        -- TIER 3 definitions (updated):
        case when aifhf.sop_team = 'Pay-Ins' and aifhf.sop_escalate_to = 'Pay-Ins' then 'Tier 3' end as payin_oshd_tier_3,
        case when aifhf.sop_team = 'Pay-Outs' and aifhf.sop_escalate_to = 'Pay-Outs' then 'Tier 3' end as payout_oshd_tier_3,
        -- This is not enough here, we'll need to further split Deel Card & Advance to separate categories with further mapping:
        --case when aifhf.sop_team = 'Deel Card & Advance' and aifhf.sop_escalate_to = 'Deel Card & Advance' then 'Tier 3' end as deel_card_and_advance_oshd_tier_3,
        case
            when (
                    (aifhf.sop_team = 'Deel Card & Advance' and aifhf.sop_escalate_to = 'Deel Card & Advance')
                    and (i.issue_type = 'FinTech - Deel Advance'
                    or i.l2_and_l3_main_or_sub_category in ('Deel Advance Eligibility', 'Deel Advance Repayment', 'Deel Advance Other', 'Deel Advance')
                    or i.issue_domain = 'Deel Advance')
                ) then 'Tier 3'
            end as deel_advance_oshd_tier_3,
        case
            when (
                    (aifhf.sop_team = 'Deel Card & Advance' and aifhf.sop_escalate_to = 'Deel Card & Advance')
                    and (i.issue_type = 'FinTech - Deel Card'
                    or i.l2_and_l3_main_or_sub_category in('Deel Card','Verification Issues','Transactions','Transaction Disputes','Information Update','Mastercard replacements')
                    or i.issue_domain = 'Deel Card')
                ) then 'Tier 3'
            end as deel_card_oshd_tier_3,
        -- Here comes the undefined ones that are neither Deel Card, nor Deel Advance...
        -- This is needed, because the above split might not be accurate.
        case
            when (
                    (aifhf.sop_team = 'Deel Card & Advance' and aifhf.sop_escalate_to = 'Deel Card & Advance')
                    and deel_advance_oshd_tier_3 is null
                    and deel_card_oshd_tier_3 is null
                ) then 'Tier 3'
            end as deel_undefined_card_and_advance_oshd_tier_3
    from issues as i
        left join active_issue_field_history_fields as aifhf ---
            on i.issue_id = aifhf.issue_id
),

deel_card_oshd_tier as (
    select
        th.issue_id,
        -- TIER 2 definition:
        case when (
                (issue_type in ('FinTech - Deel Card')
                    AND (th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team', 'Cards Operations Team')
                        OR th.team_handling in ('Fintech Ops', 'Technical Operations')))
                    OR
                (issue_type = 'TechOps - Payments'
                    AND th.main_category__payments in ('Deel Card')
                    AND (th.team__handling in ('Cards Operations Team', 'Fintech Customer Operations Team', 'FinTech Operations Team', 'Technical Operations Team') or th.team_handling in ('Technical Operations', 'Fintech Ops')))
                    )
            then 'Tier 2' end as deel_card_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on th.issue_id = i.issue_id
),

deel_advance_oshd_tier as (
    select
        th.issue_id,
        case when (
                (issue_type in ('FinTech - Deel Advance')
                    AND (th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team')
                        OR th.team_handling in ('Fintech Ops', 'Technical Operations')))
                    OR
                (issue_type = 'TechOps - Payments'
                    AND th.main_category__payments in ('Deel Advance')
                    AND (th.team__handling in ('Technical Operations') or th.team_handling in ('Fintech Ops')))
                    )
            then 'Tier 2' end as deel_advance_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on th.issue_id = i.issue_id
),

onboarding_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                coalesce(
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Onboarding Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'FinTech - FinCrime - 2FA Reset', 'FinTech - FinCrime - Background Checks', 'FinTech - FinCrime - Fraud Incidents', 'FinTech - FinCrime - Reviews', 'FinTech - Fraudulent Contractor Invoice Reversal', 'Subtask') and (th.team__handling = 'Onboarding Engineering Team' or th.team_handling = 'Onboarding Team') then 'Tier 3' end
                    )
            else
                coalesce(
                -- TIER 2 definitions:
                    case when i.issue_type = 'TechOps - Onboarding' and th.team_handling = 'Technical Operations' then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Onboarding Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'FinTech - FinCrime - 2FA Reset', 'FinTech - FinCrime - Background Checks', 'FinTech - FinCrime - Fraud Incidents', 'FinTech - FinCrime - Reviews', 'FinTech - Fraudulent Contractor Invoice Reversal', 'Subtask') and (th.team__handling = 'Onboarding Engineering Team' or th.team_handling = 'Onboarding Team') then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Onboarding Team' then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'FinTech - FinCrime - 2FA Reset', 'FinTech - FinCrime - Background Checks', 'FinTech - FinCrime - Fraud Incidents', 'FinTech - FinCrime - Reviews', 'FinTech - Fraudulent Contractor Invoice Reversal', 'Subtask') and (th.team__handling = 'Onboarding Engineering Team' or th.team_handling = 'Onboarding Team') then 'Tier 3' end,
                -- TIER 2 definitions:
                case when i.issue_type = ('TechOps - Onboarding') and th.team_handling = ('Technical Operations') then 'Tier 2' end
                )
        end as onboarding_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on th.issue_id = i.issue_id
),

platform_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                coalesce(
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Platform Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'FinTech - FinCrime - 2FA Reset', 'FinTech - FinCrime - Background Checks', 'FinTech - FinCrime - Fraud Incidents', 'FinTech - FinCrime - Reviews', 'FinTech - Fraudulent Contractor Invoice Reversal', 'Subtask') and (th.team__handling = 'Platform Engineering Team' or th.team_handling = 'Platform Team') then 'Tier 3' end
                    )
            else
                coalesce(
                -- TIER 2 definitions:
                    case when i.issue_type = ('TechOps - Platform') and th.team_handling = ('Technical Operations') then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Platform Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'FinTech - FinCrime - 2FA Reset', 'FinTech - FinCrime - Background Checks', 'FinTech - FinCrime - Fraud Incidents', 'FinTech - FinCrime - Reviews', 'FinTech - Fraudulent Contractor Invoice Reversal', 'Subtask') and (th.team__handling = 'Platform Engineering Team' or th.team_handling = 'Platform Team') then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Platform Team' then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'FinTech - FinCrime - 2FA Reset', 'FinTech - FinCrime - Background Checks', 'FinTech - FinCrime - Fraud Incidents', 'FinTech - FinCrime - Reviews', 'FinTech - Fraudulent Contractor Invoice Reversal', 'Subtask') and (th.team__handling = 'Platform Engineering Team' or th.team_handling = 'Platform Team') then 'Tier 3' end,
                -- TIER 2 definitions:
                case when i.issue_type = ('TechOps - Platform') and th.team_handling = ('Technical Operations') then 'Tier 2' end
                )
        end as platform_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on th.issue_id = i.issue_id
),

contracts_core_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                coalesce(
                    case when (i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') or aifhf.oshd_request_type2 = 'Non-Shield Contracts (OSHD)') and th.team_handling in ('Contract Team') then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others') and (th.team__handling = 'Contracts Engineering Team' or th.team_handling = 'Contract Team') then 'Tier 3' end
                    )
            else
                 coalesce(
                -- TIER 2 definitions:
                    case when (i.issue_type = ('TechOps - Contracts') OR aifhf.oshd_request_type2 = 'Non-Shield Contracts (OSHD)') and th.team_handling = ('Technical Operations') then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when (i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') or aifhf.oshd_request_type2 = 'Non-Shield Contracts (OSHD)') and th.team_handling in ('Contract Team') then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others') and (th.team__handling = 'Contracts Engineering Team' or th.team_handling = 'Contract Team') then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when (i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') or aifhf.oshd_request_type2 = 'Non-Shield Contracts (OSHD)') and th.team_handling in ('Contract Team') then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others') and (th.team__handling = 'Contracts Engineering Team' or th.team_handling = 'Contract Team') then 'Tier 3' end,
                -- TIER 2 definitions:
                case when (i.issue_type = ('TechOps - Contracts') OR aifhf.oshd_request_type2 = 'Non-Shield Contracts (OSHD)') and th.team_handling = ('Technical Operations') then 'Tier 2' end
                )
        end as contracts_core_oshd_tier
    from
        int_jira_changelogs_fields as th
    left join issues as i
        on th.issue_id = i.issue_id
    left join active_issue_field_history_fields as aifhf
        on aifhf.issue_id = i.issue_id
),

extra_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts') and aifhf.oshd_request_type2 = 'Extra' and th.team_handling in ('Contracts Extra Team') then 'Tier 3' end
            else
             coalesce(
                -- TIER 2 definitions:
                    case when i.issue_type in ('TechOps - Contracts') and aifhf.oshd_request_type2 = 'Extra' and th.team_handling in ('Technical Operations') then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts') and aifhf.oshd_request_type2 = 'Extra' and th.team_handling in ('Contracts Extra Team') then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when i.issue_type in ('TechOps - Contracts') and aifhf.oshd_request_type2 = 'Extra' and th.team_handling in ('Contracts Extra Team') then 'Tier 3' end,
                -- TIER 2 definitions:
                case when i.issue_type in ('TechOps - Contracts') and aifhf.oshd_request_type2 = 'Extra' and th.team_handling in ('Technical Operations') then 'Tier 2' end
                )
        end as extra_oshd_tier
    from
        int_jira_changelogs_fields as th
    left join issues as i
        on th.issue_id = i.issue_id
    left join active_issue_field_history_fields as aifhf
        on aifhf.issue_id = i.issue_id
),

shield_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                    case when aifhf.oshd_request_type2 = 'IC Contracts (Shield)' and th.team_handling in ('Contract Team') then 'Tier 3' end
            else
             coalesce(
                -- TIER 2 definitions:
                    case when aifhf.oshd_request_type2 = 'IC Contracts (Shield)' and th.team_handling in ('Technical Operations') then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when aifhf.oshd_request_type2 = 'IC Contracts (Shield)' and th.team_handling in ('Contract Team') then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when aifhf.oshd_request_type2 = 'IC Contracts (Shield)' and th.team_handling in ('Contract Team') then 'Tier 3' end,
                -- TIER 2 definitions:
                case when aifhf.oshd_request_type2 = 'IC Contracts (Shield)' and th.team_handling in ('Technical Operations') then 'Tier 2' end
                )
        end as shield_oshd_tier
    from
        int_jira_changelogs_fields as th
    left join issues as i
        on th.issue_id = i.issue_id
    left join active_issue_field_history_fields as aifhf
        on aifhf.issue_id = i.issue_id
),

integrations_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Integrations Team' then 'Tier 3' end
            else
             coalesce(
                -- TIER 2 definitions:
                    case when i.issue_type = 'TechOps - Integrations' and th.team_handling = 'Technical Operations' then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Integrations Team' then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Integrations Team' then 'Tier 3' end,
                -- TIER 2 definitions:
                case when i.issue_type = 'TechOps - Integrations' and th.team_handling = 'Technical Operations' then 'Tier 2' end
                )
        end as integrations_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on th.issue_id = i.issue_id
),

api_oshd_tier as (
    select
        th.issue_id,
        coalesce(
            -- TIER 3 definitions:
            case when i.issue_type = 'TechOps - Product API' and th.team_handling = 'Product API Team' then 'Tier 3' end,
            -- TIER 2 definitions:
            case when i.issue_type = 'TechOps - Product API' and th.team_handling = 'Technical Operations' then 'Tier 2' end
        ) as api_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on th.issue_id = i.issue_id
),

eor_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                coalesce(
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling in ('EOR Team','Payroll Team') then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others') and (th.team__handling in ('EOR Engineering Team', 'Payroll Engineering Team') or th.team_handling in ('EOR Team', 'Payroll Team')) then 'Tier 3' end
                    )
            else
                -- TIER 2 definitions:
                coalesce (
                    case when i.issue_type = 'TechOps - EOR' and th.team_handling = 'Technical Operations' then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling in ('EOR Team','Payroll Team') then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others') and (th.team__handling in ('EOR Engineering Team', 'Payroll Engineering Team') or th.team_handling in ('EOR Team', 'Payroll Team')) then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling in ('EOR Team','Payroll Team') then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others') and (th.team__handling in ('EOR Engineering Team', 'Payroll Engineering Team') or th.team_handling in ('EOR Team', 'Payroll Team')) then 'Tier 3' end,
                -- TIER 2 definitions:
                case when i.issue_type = 'TechOps - EOR' and th.team_handling = 'Technical Operations' then 'Tier 2' end
                )
        end as eor_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on th.issue_id = i.issue_id
),

combine as (
    select
        ilsp.issue_id,
        pot.payments_oshd_tier,
        piot.payin_oshd_tier,
        uot.payin_oshd_tier_3,
        uot.payout_oshd_tier_3,
        uot.deel_advance_oshd_tier_3,
        uot.deel_card_oshd_tier_3,
        uot.deel_undefined_card_and_advance_oshd_tier_3,
        poot.payout_oshd_tier,
        dcot.deel_card_oshd_tier,
        daot.deel_advance_oshd_tier,
        oot.onboarding_oshd_tier,
        plot.platform_oshd_tier,
        ccot.contracts_core_oshd_tier,
        eot.extra_oshd_tier,
        sot.shield_oshd_tier,
        iot.integrations_oshd_tier,
        aot.api_oshd_tier,
        eort.eor_oshd_tier

    from
        issues as ilsp
    left join payments_oshd_tier as pot
        on ilsp.issue_id = pot.issue_id
    left join payin_oshd_tier as piot
        on ilsp.issue_id = piot.issue_id
    left join updated_oshd_tiers as uot
        on ilsp.issue_id = uot.issue_id
    left join payout_oshd_tier as poot
        on ilsp.issue_id = poot.issue_id
    left join deel_card_oshd_tier as dcot
        on ilsp.issue_id = dcot.issue_id
    left join deel_advance_oshd_tier as daot
        on ilsp.issue_id = daot.issue_id
    left join onboarding_oshd_tier as oot
        on ilsp.issue_id = oot.issue_id
    left join platform_oshd_tier as plot
        on ilsp.issue_id = plot.issue_id
    left join contracts_core_oshd_tier as ccot
        on ilsp.issue_id = ccot.issue_id
    left join extra_oshd_tier as eot
        on ilsp.issue_id = eot.issue_id
    left join shield_oshd_tier as sot
        on ilsp.issue_id = sot.issue_id
    left join integrations_oshd_tier as iot
        on ilsp.issue_id = iot.issue_id
    left join api_oshd_tier as aot
        on ilsp.issue_id = aot.issue_id
    left join eor_oshd_tier as eort
        on ilsp.issue_id = eort.issue_id
)

select
    *
from
    combine
