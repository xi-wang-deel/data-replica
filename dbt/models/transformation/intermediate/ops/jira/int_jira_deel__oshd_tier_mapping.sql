-- int_jira_deel__oshd_tier_mapping.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['jira']
) }}

with active_issue_field_history as ( -- noqa: PRS
    select *
    from {{ ref('stg_jira_deel__issue_field_history') }} -- noqa: PRS
    where field_id in (
        -- Escalate to
        'customfield_12656',
        -- L1<>L2 Domain Custom Field
        'customfield_12417',
        -- Main-category
        'customfield_10777',
        'customfield_12443',
        'customfield_10627',
        'customfield_11213',
        'customfield_12413',
        'customfield_10779',
        'customfield_10883',
        'customfield_10980',
        -- Request Type
        'customfield_10010',
        -- Sub-category
        'customfield_10460',
        'customfield_10461',
        'customfield_10675',
        'customfield_10463',
        'customfield_10441',
        'customfield_10788',
        'customfield_10787',
        'customfield_10438',
        'customfield_10444',
        'customfield_10442',
        'customfield_10453',
        'customfield_10454',
        'customfield_10615',
        'customfield_12456',
        'customfield_10937',
        'customfield_10611',
        -- Team
        'customfield_12657'
    )
    and is_active = true
),

int_jira_changelogs_fields as (
    select
        ijc.issue_id,
        min(iff(ijc.field_name = 'Main-category - Payments', ijc.field_value_name, null)) as main_category__payments,
        min(iff(ijc.field_name = 'Team Handling', ijc.field_value_name, null)) as team_handling,
        min(iff(ijc.field_name = 'Team  Handling', ijc.field_value_name, null)) as team__handling,
        min(iff(ijc.field_name = 'Team Handling', ijc.field_value_name, null)) as team_handling_last_update_at,
        min(iff(ijc.field_name = 'Team  Handling', ijc.field_value_name, null)) as team__handling_last_update_at,
        min(iff(ijc.field_name = 'Team resolved the issue', ijc.field_value_name, null)) as team_resolved_the_issue,
        min(iff(ijc.field_name = 'Team', ijc.field_value_name, null)) as team,
        min(iff(ijc.field_name = 'Domain', ijc.field_value_name, null)) as domain,
        min(iff(ijc.field_name = 'L1<>L2 Domain Custom Field', ijc.field_value_name, null)) as l1_l2_domain_custom_field
    from {{ ref('base_jira_deel__field_history') }} as ijc
    where
        ijc.field_name in (
            'Main-category - Payments', 'Team Handling', 'Team  Handling', 'Team Handling', 'Team  Handling',
            'Team resolved the issue', 'Team', 'Domain', 'L1<>L2 Domain Custom Field'
        )
        and ijc.is_update_active = true
        and ijc.field_value_name is not null
    group by 1
),

field_option as (
    select *
    from {{ ref('stg_jira_deel__field_option') }}
),

issue as (
    select
        issue_id,
        issue_key,
        issue_type,
        project_key
    from {{ ref('base_jira_deel__issues') }}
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
        ifh.field_id in (
            'customfield_10777',
            'customfield_12443',
            'customfield_10627',
            'customfield_11213',
            'customfield_12413',
            'customfield_10779',
            'customfield_10883',
            'customfield_10980',
            'customfield_10460',
            'customfield_10461',
            'customfield_10463',
            'customfield_10675',
            'customfield_10441',
            'customfield_10788',
            'customfield_10787',
            'customfield_10438',
            'customfield_10444',
            'customfield_10442',
            'customfield_10453',
            'customfield_10454',
            'customfield_10615',
            'customfield_12456',
            'customfield_10937',
            'customfield_10611'
        )
    qualify row_number() over (partition by ifh.issue_id order by ifh.field_updated_at) = 1 --supposed to be only 1 field per new SOP, but need to qualify to prevent failure for past tickets
),

issues as (
    select
        ji.issue_id,
        ji.issue_key,
        ji.project_key,
        ji.issue_type,
        ido.issue_domain,
        l2sub.l2_and_l3_main_or_sub_category,
        iff(ji.project_key = 'OSHD', 'OSHD', 'INTSD') as project_key_category

    from -- noqa: PRS
        issue as ji
        left join issue_domain as ido
            on ji.issue_id = ido.issue_id
        left join sop_l2_escalation_subcategory as l2sub
            on ji.issue_id = l2sub.issue_id
    where ji.project_key in ('OSHD', 'INTSD')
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
            on
                fo.id::string = ifh.value::string
                and ifh.field_id in ('customfield_10010', 'customfield_12657', 'customfield_12656')
                and ifh.value is not null
    group by 1
),

------------------------------------- reviewed_line reference
payin_oshd_tier as (
    select
        th.issue_id,
        case
            when
                true
                and i.issue_type in ('FinTech - Invoices')
                or (i.issue_type in ('TechOps - Payments') and th.main_category__payments = 'Client Invoices & Payment')
                and (
                    th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team')
                    or th.team_handling in ('Fintech Ops', 'Technical Operations')
                    or th.team_resolved_the_issue in ('Fintech Customer Operations')
                    or th.team in ('Fintech Support')
                )
                then 'Tier 2'
        end as payin_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
),

payout_oshd_tier as (
    select
        th.issue_id,
        case
            when
                (
                    (
                        i.issue_type in ('FinTech - Withdrawal', 'FinTech - Withdrawal - Others')
                        or (i.issue_type in ('TechOps - Payments') and th.main_category__payments = 'Contractor Withdrawals')
                    )
                    and (
                        th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team')
                        or th.team_handling in ('Fintech Ops', 'Technical Operations')
                        or th.team_resolved_the_issue in ('Fintech Customer Operations')
                        or th.team in ('Fintech Support')
                    )
                )
                then 'Tier 2'
        end as payouts_contractors_oshd_tier,
        case
            when
                (
                    (
                        i.issue_type in ('FinTech EOR and GP Payments')
                        or (i.issue_type in ('TechOps - Payments') and th.main_category__payments = 'EOR Payments')
                    )
                    and ((
                        th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team')
                        or th.team_handling in ('Fintech Ops', 'Technical Operations')
                    )
                    or th.team_resolved_the_issue in ('Fintech Customer Operations')
                    or th.team in ('Fintech Support'))
                )
                then 'Tier 2'
        end as payouts_eor_gp_payouts_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
),

updated_oshd_tiers as (
    select
        i.issue_id,

        -- TIER 3 definitions (updated):
        case when aifhf.sop_team in ('Pay-Ins', 'Fintech Client Experience') and aifhf.sop_escalate_to in ('Pay-Ins', 'Fintech Client Experience') then 'Tier 3' end as payin_oshd_tier_3,

        -- We have to further split Pay-Outs to Contractors and EOR/GP Payouts
        case when aifhf.sop_team = 'Pay-Outs' and aifhf.sop_escalate_to = 'Pay-Outs' then 'Tier 3' end as payout_oshd_tier_3,
        -- This is not enough here, we'll need to further split Deel Card & Advance to separate categories with further mapping:
        --case when aifhf.sop_team = 'Deel Card & Advance' and aifhf.sop_escalate_to = 'Deel Card & Advance' then 'Tier 3' end as deel_card_and_advance_oshd_tier_3,
        case
            when (
                (
                    aifhf.sop_team in ('Deel Card & Advance', 'Deel Advance', 'Deel Card', 'Cards Operations')
                    and aifhf.sop_escalate_to in ('Deel Card & Advance', 'Deel Advance', 'Deel Card', 'Cards Operations')
                )
                and (
                    i.issue_type = 'FinTech - Deel Advance'
                    or i.l2_and_l3_main_or_sub_category in (
                        'Deel Advance Eligibility', 'Deel Advance Repayment', 'Deel Advance Other', 'Deel Advance'
                    )
                    or i.issue_domain = 'Deel Advance'
                )
            ) then 'Tier 3'
        end as deel_advance_oshd_tier_3,
        case
            when (
                (
                    aifhf.sop_team in ('Deel Card & Advance', 'Deel Advance', 'Deel Card', 'Cards Operations')
                    and aifhf.sop_escalate_to in ('Deel Card & Advance', 'Deel Advance', 'Deel Card', 'Cards Operations')
                )
                and (
                    i.issue_type = 'FinTech - Deel Card'
                    or i.l2_and_l3_main_or_sub_category in (
                        'Deel Card', 'Verification Issues', 'Transactions', 'Transaction Disputes', 'Information Update', 'Mastercard replacements'
                    )
                    or i.issue_domain = 'Deel Card'
                )
            ) then 'Tier 3'
        end as deel_card_oshd_tier_3,
        -- Here comes the undefined ones that are neither Deel Card, nor Deel Advance...
        -- This is needed, because the above split might not be accurate.
        case
            when (
                (
                    aifhf.sop_team in ('Deel Card & Advance', 'Deel Advance', 'Deel Card', 'Cards Operations')
                    and aifhf.sop_escalate_to in ('Deel Card & Advance', 'Deel Card', 'Cards Operations')
                )
                and deel_advance_oshd_tier_3 is null
                and deel_card_oshd_tier_3 is null
            ) then 'Tier 3'
        end as deel_undefined_card_and_advance_oshd_tier_3
    from
        issues as i
        left join active_issue_field_history_fields as aifhf ---
            on i.issue_id = aifhf.issue_id
    where i.project_key_category = 'OSHD'
),

deel_card_oshd_tier as (
    select
        th.issue_id,
        -- TIER 2 definition:
        case
            when
                true
                and i.issue_type in ('FinTech - Deel Card') or (i.issue_type in ('TechOps - Payments') and th.main_category__payments = 'Deel Card')
                and (
                    th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team')
                    or th.team_handling in ('Fintech Ops', 'Technical Operations')
                    or th.team_resolved_the_issue in ('Fintech Customer Operations')
                    or th.team in ('Fintech Support')
                )
                then 'Tier 2'
        end as deel_card_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
),

deel_advance_oshd_tier as (
    select
        th.issue_id,
        case
            when
                true
                and i.issue_type in ('FinTech - Deel Advance')
                or (i.issue_type in ('TechOps - Payments') and th.main_category__payments = 'Deel Advance')
                and (
                    th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team')
                    or th.team_handling in ('Fintech Ops', 'Technical Operations')
                    or th.team_resolved_the_issue in ('Fintech Customer Operations')
                    or th.team in ('Fintech Support')
                )
                then 'Tier 2'
        end as deel_advance_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
),

onboarding_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
            when (th.team_handling_last_update_at is not null) and (th.team__handling_last_update_at is not null)
                then
                    case
                        when th.team__handling_last_update_at > th.team_handling_last_update_at
                            then
                                -- TIER 3 definitions:
                                coalesce(
                                    case
                                        when
                                            i.issue_type in (
                                                'TechOps - Contracts',
                                                'TechOps - Deposit Refunds',
                                                'TechOps - EOR',
                                                'TechOps - Home',
                                                'TechOps - Integrations',
                                                'TechOps - Invoices',
                                                'TechOps - Onboarding',
                                                'TechOps - Other',
                                                'TechOps - Platform',
                                                'TechOps - Sorted',
                                                'Subtask'
                                            )
                                            and th.team_handling = 'Onboarding Team'
                                            then 'Tier 3'
                                    end,
                                    case
                                        when
                                            i.issue_type in (
                                                'FinTech - Deel Advance',
                                                'FinTech - Deel Card',
                                                'FinTech - EOR Payments',
                                                'FinTech - Invoices',
                                                'FinTech - Others',
                                                'FinTech - Withdrawal',
                                                'FinTech - Withdrawal - Others',
                                                'FinTech - FinCrime - 2FA Reset',
                                                'FinTech - FinCrime - Background Checks',
                                                'FinTech - FinCrime - Fraud Incidents',
                                                'FinTech - FinCrime - Reviews',
                                                'FinTech - Fraudulent Contractor Invoice Reversal',
                                                'Subtask'
                                            )
                                            and (th.team__handling = 'Onboarding Engineering Team' or th.team_handling = 'Onboarding Team')
                                            then 'Tier 3'
                                    end
                                )
                        else
                            coalesce(
                                -- TIER 2 definitions:
                                case when i.issue_type = 'TechOps - Onboarding' and th.team_handling = 'Technical Operations' then 'Tier 2' end,
                                -- TIER 3 definitions:
                                case
                                    when
                                        i.issue_type in (
                                            'TechOps - Contracts',
                                            'TechOps - Deposit Refunds',
                                            'TechOps - EOR',
                                            'TechOps - Home',
                                            'TechOps - Integrations',
                                            'TechOps - Invoices',
                                            'TechOps - Onboarding',
                                            'TechOps - Other',
                                            'TechOps - Platform',
                                            'TechOps - Sorted',
                                            'Subtask'
                                        )
                                        and th.team_handling = 'Onboarding Team'
                                        then 'Tier 3'
                                end,
                                case
                                    when
                                        i.issue_type in (
                                            'FinTech - Deel Advance',
                                            'FinTech - Deel Card',
                                            'FinTech - EOR Payments',
                                            'FinTech - Invoices',
                                            'FinTech - Others',
                                            'FinTech - Withdrawal',
                                            'FinTech - Withdrawal - Others',
                                            'FinTech - FinCrime - 2FA Reset',
                                            'FinTech - FinCrime - Background Checks',
                                            'FinTech - FinCrime - Fraud Incidents',
                                            'FinTech - FinCrime - Reviews',
                                            'FinTech - Fraudulent Contractor Invoice Reversal',
                                            'Subtask'
                                        )
                                        and (th.team__handling = 'Onboarding Engineering Team' or th.team_handling = 'Onboarding Team')
                                        then 'Tier 3'
                                end
                            )
                    end
            -- In any other case, we use the following definition:
            else
                coalesce(
                -- TIER 3 definitions --
                    case
                        when
                            i.issue_type in (
                                'TechOps - Contracts',
                                'TechOps - Deposit Refunds',
                                'TechOps - EOR',
                                'TechOps - Home',
                                'TechOps - Integrations',
                                'TechOps - Invoices',
                                'TechOps - Onboarding',
                                'TechOps - Other',
                                'TechOps - Platform',
                                'TechOps - Sorted',
                                'Subtask'
                            )
                            and th.team_handling = 'Onboarding Team'
                            then 'Tier 3'
                    end,
                    case
                        when
                            i.issue_type in (
                                'FinTech - Deel Advance',
                                'FinTech - Deel Card',
                                'FinTech - EOR Payments',
                                'FinTech - Invoices',
                                'FinTech - Others',
                                'FinTech - Withdrawal',
                                'FinTech - Withdrawal - Others',
                                'FinTech - FinCrime - 2FA Reset',
                                'FinTech - FinCrime - Background Checks',
                                'FinTech - FinCrime - Fraud Incidents',
                                'FinTech - FinCrime - Reviews',
                                'FinTech - Fraudulent Contractor Invoice Reversal',
                                'Subtask'
                            )
                            and (th.team__handling = 'Onboarding Engineering Team' or th.team_handling = 'Onboarding Team')
                            then 'Tier 3'
                    end,
                    -- latest as of Oct 2023
                    case
                        when
                            (i.issue_type in ('ENG - Escalations', 'Payments Operations - Escalations') and th.team = 'Onboarding')
                            or th.team = 'Onboarding'
                            then 'Tier 3'
                    end, -- order by created desc ??

                    -- TIER 2 definitions --
                    case when i.issue_type = ('TechOps - Onboarding') and th.team_handling = ('Technical Operations') then 'Tier 2' end,
                    -- latest as of Oct 2023
                    case
                        when
                            (i.issue_type = 'TechOps - Onboarding' and th.team_handling = 'Technical Operations')
                            or
                            (i.issue_type = 'TechOps - Onboarding' and th.team = 'Technical Support')
                            then 'Tier 2'
                    end
                )
        end as onboarding_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
),

platform_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
            when (th.team_handling_last_update_at is not null) and (th.team__handling_last_update_at is not null)
                then
                    case
                        when th.team__handling_last_update_at > th.team_handling_last_update_at
                            then
                                -- TIER 3 definitions:
                                coalesce(
                                    case
                                        when
                                            i.issue_type in (
                                                'TechOps - Contracts',
                                                'TechOps - Deposit Refunds',
                                                'TechOps - EOR',
                                                'TechOps - Home',
                                                'TechOps - Integrations',
                                                'TechOps - Invoices',
                                                'TechOps - Onboarding',
                                                'TechOps - Other',
                                                'TechOps - Platform',
                                                'TechOps - Sorted',
                                                'Subtask'
                                            )
                                            and th.team_handling = 'Platform Team'
                                            then 'Tier 3'
                                    end,
                                    case
                                        when
                                            i.issue_type in (
                                                'FinTech - Deel Advance',
                                                'FinTech - Deel Card',
                                                'FinTech - EOR Payments',
                                                'FinTech - Invoices',
                                                'FinTech - Others',
                                                'FinTech - Withdrawal',
                                                'FinTech - Withdrawal - Others',
                                                'FinTech - FinCrime - 2FA Reset',
                                                'FinTech - FinCrime - Background Checks',
                                                'FinTech - FinCrime - Fraud Incidents',
                                                'FinTech - FinCrime - Reviews',
                                                'FinTech - Fraudulent Contractor Invoice Reversal',
                                                'Subtask'
                                            )
                                            and (th.team__handling = 'Platform Engineering Team' or th.team_handling = 'Platform Team')
                                            then 'Tier 3'
                                    end
                                )
                        else
                            coalesce(
                                -- TIER 2 definitions:
                                case when i.issue_type = ('TechOps - Platform') and th.team_handling = ('Technical Operations') then 'Tier 2' end,
                                -- TIER 3 definitions:
                                case
                                    when
                                        i.issue_type in (
                                            'TechOps - Contracts',
                                            'TechOps - Deposit Refunds',
                                            'TechOps - EOR',
                                            'TechOps - Home',
                                            'TechOps - Integrations',
                                            'TechOps - Invoices',
                                            'TechOps - Onboarding',
                                            'TechOps - Other',
                                            'TechOps - Platform',
                                            'TechOps - Sorted',
                                            'Subtask'
                                        )
                                        and th.team_handling = 'Platform Team'
                                        then 'Tier 3'
                                end,
                                case
                                    when
                                        i.issue_type in (
                                            'FinTech - Deel Advance',
                                            'FinTech - Deel Card',
                                            'FinTech - EOR Payments',
                                            'FinTech - Invoices',
                                            'FinTech - Others',
                                            'FinTech - Withdrawal',
                                            'FinTech - Withdrawal - Others',
                                            'FinTech - FinCrime - 2FA Reset',
                                            'FinTech - FinCrime - Background Checks',
                                            'FinTech - FinCrime - Fraud Incidents',
                                            'FinTech - FinCrime - Reviews',
                                            'FinTech - Fraudulent Contractor Invoice Reversal',
                                            'Subtask'
                                        )
                                        and (th.team__handling = 'Platform Engineering Team' or th.team_handling = 'Platform Team')
                                        then 'Tier 3'
                                end
                            )
                    end
            -- In any other case, we use the following definition:
            else
                coalesce(
                -- TIER 3 definitions --
                    case
                        when
                            i.issue_type in (
                                'TechOps - Contracts',
                                'TechOps - Deposit Refunds',
                                'TechOps - EOR',
                                'TechOps - Home',
                                'TechOps - Integrations',
                                'TechOps - Invoices',
                                'TechOps - Onboarding',
                                'TechOps - Other',
                                'TechOps - Platform',
                                'TechOps - Sorted',
                                'Subtask'
                            )
                            and th.team_handling = 'Platform Team'
                            then 'Tier 3'
                    end,
                    case
                        when
                            i.issue_type in (
                                'FinTech - Deel Advance',
                                'FinTech - Deel Card',
                                'FinTech - EOR Payments',
                                'FinTech - Invoices',
                                'FinTech - Others',
                                'FinTech - Withdrawal',
                                'FinTech - Withdrawal - Others',
                                'FinTech - FinCrime - 2FA Reset',
                                'FinTech - FinCrime - Background Checks',
                                'FinTech - FinCrime - Fraud Incidents',
                                'FinTech - FinCrime - Reviews',
                                'FinTech - Fraudulent Contractor Invoice Reversal',
                                'Subtask'
                            )
                            and (th.team__handling = 'Platform Engineering Team' or th.team_handling = 'Platform Team')
                            then 'Tier 3'
                    end,
                    -- latest as of Oct 2023
                    case
                        when
                            (i.issue_type in ('ENG - Escalations', 'Payments Operations - Escalations') and th.team = 'Platform')
                            or th.team = 'Platform'
                            then 'Tier 3'
                    end, -- order by created desc ??

                    -- TIER 2 definitions --
                    case when i.issue_type = ('TechOps - Platform') and th.team_handling = ('Technical Operations') then 'Tier 2' end,
                    -- latest as of Oct 2023
                    case
                        when
                            (i.issue_type = 'TechOps - Platform' and th.team_handling = 'Technical Operations')
                            or
                            (i.issue_type = 'TechOps - Platform' and th.team = 'Technical Support')
                            then 'Tier 2'
                    end
                )
        end as platform_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
),

contracts_core_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
            when (th.team_handling_last_update_at is not null) and (th.team__handling_last_update_at is not null)
                then
                    case
                        when th.team__handling_last_update_at > th.team_handling_last_update_at
                            then
                                -- TIER 3 definitions:
                                coalesce(
                                    case
                                        when
                                            (
                                                i.issue_type in (
                                                    'TechOps - Contracts',
                                                    'TechOps - Deposit Refunds',
                                                    'TechOps - EOR',
                                                    'TechOps - Home',
                                                    'TechOps - Integrations',
                                                    'TechOps - Invoices',
                                                    'TechOps - Onboarding',
                                                    'TechOps - Other',
                                                    'TechOps - Platform',
                                                    'TechOps - Sorted',
                                                    'Subtask'
                                                )
                                                or aifhf.oshd_request_type2 = 'Non-Shield Contracts (OSHD)'
                                            )
                                            and th.team_handling in ('Contract Team')
                                            then 'Tier 3'
                                    end,
                                    case
                                        when
                                            i.issue_type in (
                                                'FinTech - Deel Advance',
                                                'FinTech - Deel Card',
                                                'FinTech - EOR Payments',
                                                'FinTech - Invoices',
                                                'FinTech - Others',
                                                'FinTech - Withdrawal',
                                                'FinTech - Withdrawal - Others'
                                            )
                                            and (th.team__handling = 'Contracts Engineering Team' or th.team_handling = 'Contract Team')
                                            then 'Tier 3'
                                    end
                                )
                        else
                            coalesce(
                                -- TIER 2 definitions:
                                case
                                    when
                                        (i.issue_type = ('TechOps - Contracts') or aifhf.oshd_request_type2 = 'Non-Shield Contracts (OSHD)')
                                        and th.team_handling = ('Technical Operations')
                                        then 'Tier 2'
                                end,
                                -- TIER 3 definitions:
                                case
                                    when
                                        (
                                            i.issue_type in (
                                                'TechOps - Contracts',
                                                'TechOps - Deposit Refunds',
                                                'TechOps - EOR',
                                                'TechOps - Home',
                                                'TechOps - Integrations',
                                                'TechOps - Invoices',
                                                'TechOps - Onboarding',
                                                'TechOps - Other',
                                                'TechOps - Platform',
                                                'TechOps - Sorted',
                                                'Subtask'
                                            )
                                            or aifhf.oshd_request_type2 = 'Non-Shield Contracts (OSHD)'
                                        )
                                        and th.team_handling in ('Contract Team')
                                        then 'Tier 3'
                                end,
                                case
                                    when
                                        i.issue_type in (
                                            'FinTech - Deel Advance',
                                            'FinTech - Deel Card',
                                            'FinTech - EOR Payments',
                                            'FinTech - Invoices',
                                            'FinTech - Others',
                                            'FinTech - Withdrawal',
                                            'FinTech - Withdrawal - Others'
                                        )
                                        and (th.team__handling = 'Contracts Engineering Team' or th.team_handling = 'Contract Team')
                                        then 'Tier 3'
                                end
                            )
                    end
            -- In any other case, we use the following definition:
            else
                coalesce(
                -- TIER 3 definitions:
                    case
                        when
                            (
                                i.issue_type in (
                                    'TechOps - Contracts',
                                    'TechOps - Deposit Refunds',
                                    'TechOps - EOR',
                                    'TechOps - Home',
                                    'TechOps - Integrations',
                                    'TechOps - Invoices',
                                    'TechOps - Onboarding',
                                    'TechOps - Other',
                                    'TechOps - Platform',
                                    'TechOps - Sorted',
                                    'Subtask'
                                )
                                or aifhf.oshd_request_type2 = 'Non-Shield Contracts (OSHD)'
                            )
                            and th.team_handling in ('Contract Team')
                            then 'Tier 3'
                    end,
                    case
                        when
                            i.issue_type in (
                                'FinTech - Deel Advance',
                                'FinTech - Deel Card',
                                'FinTech - EOR Payments',
                                'FinTech - Invoices',
                                'FinTech - Others',
                                'FinTech - Withdrawal',
                                'FinTech - Withdrawal - Others'
                            )
                            and (th.team__handling = 'Contracts Engineering Team' or th.team_handling = 'Contract Team')
                            then 'Tier 3'
                    end,
                    -- TIER 2 definitions:
                    case
                        when
                            (i.issue_type = ('TechOps - Contracts') or aifhf.oshd_request_type2 = 'Non-Shield Contracts (OSHD)')
                            and th.team_handling = ('Technical Operations')
                            then 'Tier 2'
                    end
                )
        end as contracts_core_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
        left join active_issue_field_history_fields as aifhf
            on i.issue_id = aifhf.issue_id
),

extra_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
            when (th.team_handling_last_update_at is not null) and (th.team__handling_last_update_at is not null)
                then
                    case
                        when th.team__handling_last_update_at > th.team_handling_last_update_at
                            then
                                -- TIER 3 definitions:
                                case
                                    when
                                        i.issue_type in ('TechOps - Contracts')
                                        and aifhf.oshd_request_type2 = 'Extra'
                                        and th.team_handling in ('Contracts Extra Team')
                                        then 'Tier 3'
                                end
                        else
                            coalesce(
                                -- TIER 2 definitions:
                                case
                                    when
                                        i.issue_type in ('TechOps - Contracts')
                                        and aifhf.oshd_request_type2 = 'Extra'
                                        and th.team_handling in ('Technical Operations')
                                        then 'Tier 2'
                                end,
                                -- TIER 3 definitions:
                                case
                                    when
                                        i.issue_type in ('TechOps - Contracts')
                                        and aifhf.oshd_request_type2 = 'Extra'
                                        and th.team_handling in ('Contracts Extra Team')
                                        then 'Tier 3'
                                end
                            )
                    end
            -- In any other case, we use the following definition:
            else
                coalesce(
                -- TIER 3 definitions:
                    case
                        when
                            i.issue_type in ('TechOps - Contracts')
                            and aifhf.oshd_request_type2 = 'Extra'
                            and th.team_handling in ('Contracts Extra Team')
                            then 'Tier 3'
                    end,
                    -- TIER 2 definitions:
                    case
                        when
                            i.issue_type in ('TechOps - Contracts')
                            and aifhf.oshd_request_type2 = 'Extra'
                            and th.team_handling in ('Technical Operations')
                            then 'Tier 2'
                    end
                )
        end as extra_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
        left join active_issue_field_history_fields as aifhf
            on i.issue_id = aifhf.issue_id
),

shield_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
            when (th.team_handling_last_update_at is not null) and (th.team__handling_last_update_at is not null)
                then
                    case
                        when th.team__handling_last_update_at > th.team_handling_last_update_at
                            then
                                -- TIER 3 definitions:
                                case
                                    when aifhf.oshd_request_type2 = 'IC Contracts (Shield)' and th.team_handling in ('Contract Team') then 'Tier 3'
                                end
                        else
                            coalesce(
                                -- TIER 2 definitions:
                                case
                                    when
                                        aifhf.oshd_request_type2 = 'IC Contracts (Shield)' and th.team_handling in ('Technical Operations')
                                        then 'Tier 2'
                                end,
                                -- TIER 3 definitions:
                                case
                                    when aifhf.oshd_request_type2 = 'IC Contracts (Shield)' and th.team_handling in ('Contract Team') then 'Tier 3'
                                end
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
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
        left join active_issue_field_history_fields as aifhf
            on i.issue_id = aifhf.issue_id
),

integrations_oshd_tier as (
    select
        th.issue_id,
        -- Here, TIER 3 should take precedence (for OSHD tickets) as per Guilherme Viana
        coalesce(
            -- TIER 2 definitions (for INTSD):
            case when (i.issue_type = 'TechOps - Integrations') then 'Tier 2' end,
            -- TIER 3 definition:
            case
                when (i.issue_type = 'TechOps - Integrations' and th.team_handling in ('Integrations Team')) or th.team = 'Integrations' then 'Tier 3'
            end,
            -- TIER 2 definition:
            case
                when
                    (i.issue_type = 'TechOps - Integrations' and (th.team_handling in ('Technical Operations') or th.team = 'Technical Support'))
                    then 'Tier 2'
            end
        )
            as integrations_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on th.issue_id = i.issue_id --both OSHD & INTSD
),

api_oshd_tier as (
    select
        th.issue_id,
        coalesce(
            -- TIER 3 definitions:
            case when (i.issue_type = 'TechOps - Product API' and th.team_handling = 'Product API Team') or th.team = 'Product API' then 'Tier 3' end,
            -- TIER 2 definitions:
            case
                when
                    i.issue_type = 'TechOps - Product API' and (th.team_handling = 'Technical Operations' or th.team = 'Technical Support')
                    then 'Tier 2'
            end
        ) as api_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
),

eor_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
            when (th.team_handling_last_update_at is not null) and (th.team__handling_last_update_at is not null)
                then
                    case
                        when th.team__handling_last_update_at > th.team_handling_last_update_at
                            then
                                -- TIER 3 definitions:
                                coalesce(
                                    case
                                        when
                                            i.issue_type in (
                                                'TechOps - Contracts',
                                                'TechOps - Deposit Refunds',
                                                'TechOps - EOR',
                                                'TechOps - Home',
                                                'TechOps - Integrations',
                                                'TechOps - Invoices',
                                                'TechOps - Onboarding',
                                                'TechOps - Other',
                                                'TechOps - Platform',
                                                'TechOps - Sorted',
                                                'Subtask'
                                            )
                                            and th.team_handling in ('EOR Team', 'Payroll Team')
                                            then 'Tier 3'
                                    end,
                                    case
                                        when
                                            i.issue_type in (
                                                'FinTech - Deel Advance',
                                                'FinTech - Deel Card',
                                                'FinTech - EOR Payments',
                                                'FinTech - Invoices',
                                                'FinTech - Others',
                                                'FinTech - Withdrawal',
                                                'FinTech - Withdrawal - Others'
                                            )
                                            and (
                                                th.team__handling in ('EOR Engineering Team', 'Payroll Engineering Team')
                                                or th.team_handling in ('EOR Team', 'Payroll Team')
                                            )
                                            then 'Tier 3'
                                    end
                                )
                        else
                            -- TIER 2 definitions:
                            coalesce(
                                case when i.issue_type = 'TechOps - EOR' and th.team_handling = 'Technical Operations' then 'Tier 2' end,
                                -- TIER 3 definitions:
                                case
                                    when
                                        i.issue_type in (
                                            'TechOps - Contracts',
                                            'TechOps - Deposit Refunds',
                                            'TechOps - EOR',
                                            'TechOps - Home',
                                            'TechOps - Integrations',
                                            'TechOps - Invoices',
                                            'TechOps - Onboarding',
                                            'TechOps - Other',
                                            'TechOps - Platform',
                                            'TechOps - Sorted',
                                            'Subtask'
                                        )
                                        and th.team_handling in ('EOR Team', 'Payroll Team')
                                        then 'Tier 3'
                                end,
                                case
                                    when
                                        i.issue_type in (
                                            'FinTech - Deel Advance',
                                            'FinTech - Deel Card',
                                            'FinTech - EOR Payments',
                                            'FinTech - Invoices',
                                            'FinTech - Others',
                                            'FinTech - Withdrawal',
                                            'FinTech - Withdrawal - Others'
                                        )
                                        and (
                                            th.team__handling in ('EOR Engineering Team', 'Payroll Engineering Team')
                                            or th.team_handling in ('EOR Team', 'Payroll Team')
                                        )
                                        then 'Tier 3'
                                end
                            )
                    end
            -- In any other case, we use the following definition:
            else
                coalesce(
                -- TIER 3 definitions:
                    case
                        when
                            i.issue_type in (
                                'TechOps - Contracts',
                                'TechOps - Deposit Refunds',
                                'TechOps - EOR',
                                'TechOps - Home',
                                'TechOps - Integrations',
                                'TechOps - Invoices',
                                'TechOps - Onboarding',
                                'TechOps - Other',
                                'TechOps - Platform',
                                'TechOps - Sorted',
                                'Subtask'
                            )
                            and th.team_handling in ('EOR Team', 'Payroll Team')
                            then 'Tier 3'
                    end,
                    case
                        when
                            i.issue_type in (
                                'FinTech - Deel Advance',
                                'FinTech - Deel Card',
                                'FinTech - EOR Payments',
                                'FinTech - Invoices',
                                'FinTech - Others',
                                'FinTech - Withdrawal',
                                'FinTech - Withdrawal - Others'
                            )
                            and (
                                th.team__handling in ('EOR Engineering Team', 'Payroll Engineering Team')
                                or th.team_handling in ('EOR Team', 'Payroll Team')
                            )
                            then 'Tier 3'
                    end,
                    -- TIER 2 definitions:
                    case when i.issue_type = 'TechOps - EOR' and th.team_handling = 'Technical Operations' then 'Tier 2' end
                )
        end as eor_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
),

verification_oshd_tier as (
    select
        th.issue_id,
        coalesce(
            case
                when (i.issue_type in ('ENG - Escalations', 'Payments Operations - Escalations') and th.team = 'Verifications')
                    then 'Tier 3'
            end,
            case
                when (i.issue_type = 'TechOps - Verifications' and th.team = 'Technical Support')
                    then 'Tier 2'
            end
        ) as verification_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
),

documents_oshd_tier as (
    select
        th.issue_id,
        coalesce(
            case
                when (i.issue_type in ('ENG - Escalations', 'Payments Operations - Escalations') and th.team = 'Documents')
                    then 'Tier 3'
            end,
            case
                when (i.issue_type = 'TechOps - Documents' and th.team = 'Technical Support')
                    then 'Tier 2'
            end
        ) as documents_oshd_tier
    from
        int_jira_changelogs_fields as th
        left join issues as i
            on
                th.issue_id = i.issue_id
                and i.project_key_category = 'OSHD'
),

combine as (
    select
        ilsp.issue_id,

        -- Fintech & Connectivity fields
        case
            when coalesce(piot.payin_oshd_tier, uot.payin_oshd_tier_3) is not null then 'Pay-In'
            when poot.payouts_contractors_oshd_tier is not null then 'Pay-Out (Contractors)'
            when poot.payouts_eor_gp_payouts_oshd_tier is not null then 'Pay-Out (EOR/GP Payout)'
            when coalesce(daot.deel_advance_oshd_tier, uot.deel_advance_oshd_tier_3) is not null then 'Deel Advance'
            when coalesce(dcot.deel_card_oshd_tier, uot.deel_card_oshd_tier_3) is not null then 'Deel Card'
            when uot.deel_undefined_card_and_advance_oshd_tier_3 is not null then 'Undefined Deel Card & Advance'
            when iot.integrations_oshd_tier is not null then 'Integrations'
            when aot.api_oshd_tier is not null then 'API'
        end as fintech_and_connectivity_team,
        case
            when coalesce(piot.payin_oshd_tier, uot.payin_oshd_tier_3) is not null then coalesce(uot.payin_oshd_tier_3, piot.payin_oshd_tier)
            when poot.payouts_contractors_oshd_tier is not null then poot.payouts_contractors_oshd_tier
            when poot.payouts_eor_gp_payouts_oshd_tier is not null then poot.payouts_eor_gp_payouts_oshd_tier
            when uot.payout_oshd_tier_3 is not null then uot.payout_oshd_tier_3
            when
                coalesce(daot.deel_advance_oshd_tier, uot.deel_advance_oshd_tier_3) is not null
                then coalesce(uot.deel_advance_oshd_tier_3, daot.deel_advance_oshd_tier)
            when
                coalesce(dcot.deel_card_oshd_tier, uot.deel_card_oshd_tier_3) is not null
                then coalesce(uot.deel_card_oshd_tier_3, dcot.deel_card_oshd_tier)
            when uot.deel_undefined_card_and_advance_oshd_tier_3 is not null then uot.deel_undefined_card_and_advance_oshd_tier_3
            when iot.integrations_oshd_tier is not null then iot.integrations_oshd_tier
            when aot.api_oshd_tier is not null then aot.api_oshd_tier
        end as fintech_and_connectivity_oshd_tier,

        -- Pay-Ins
        piot.payin_oshd_tier,
        --piot.payin_oshd_tier_3,
        uot.payin_oshd_tier_3,

        -- Pay-Outs
        poot.payouts_contractors_oshd_tier,
        poot.payouts_eor_gp_payouts_oshd_tier,
        uot.payout_oshd_tier_3,
        --poot.payouts_contractors_oshd_tier_3, -- TODO: Add this later, when L3 is defined for the split Pay-Outs
        --poot.payouts_eor_gp_payouts_oshd_tier_3,

        -- Deel Card & Advance
        daot.deel_advance_oshd_tier,
        dcot.deel_card_oshd_tier,
        uot.deel_advance_oshd_tier_3,
        uot.deel_card_oshd_tier_3,
        uot.deel_undefined_card_and_advance_oshd_tier_3,

        -- Onboarding
        oot.onboarding_oshd_tier,

        -- Platform
        plot.platform_oshd_tier,

        -- Contracts Core
        ccot.contracts_core_oshd_tier,

        -- Extra
        eot.extra_oshd_tier,

        -- Shield
        sot.shield_oshd_tier,

        -- Integrations
        iot.integrations_oshd_tier,

        -- API
        aot.api_oshd_tier,

        -- EOR
        eort.eor_oshd_tier,

        -- Verifications
        vert.verification_oshd_tier,

        -- Documents
        dot.documents_oshd_tier
    from
        issues as ilsp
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
        left join verification_oshd_tier as vert
            on ilsp.issue_id = vert.issue_id
        left join documents_oshd_tier as dot
            on ilsp.issue_id = dot.issue_id
)

select *
from
    combine
