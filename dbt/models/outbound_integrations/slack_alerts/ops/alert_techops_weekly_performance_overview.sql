-- alert_techops_weekly_performance_overview.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with date_range as (
    select
        dateadd('day', -14, date_trunc('week', current_date())) as start_date,
        dateadd('day', 14, dateadd('day', -14, date_trunc('week', current_date()))) as end_date
),

zd_tickets as (
    select
        tickets.ticket_id,
        tickets.created_at,
        tickets.status,
        tickets.first_reply_time_calendar_seconds,
        tickets.resolution_time_calendar_seconds,
        tickets.was_first_reply_time_sla_breached,
        tickets.first_reply_time_sla_instances,
        tickets.next_reply_time_sla_breaches,
        tickets.next_reply_time_sla_instances,
        tickets_history_fact.solved
    from {{ ref('zendesk_support_deel__tickets') }} as tickets
        left join {{ ref('zendesk_support_deel__groups') }} as groups
            on tickets.group_id = groups.group_id
        left join {{ ref('zendesk_support_deel__tickets_history_fact') }} as tickets_history_fact
            on tickets.ticket_id = tickets_history_fact.ticket_id
    where groups.name = 'TechOps - Integrations'

),

jira_issues as (
    select
        issue_id,
        created_at,
        resolved_at,
        issue_domain,
        was_escalated,
        priority,
        resolution
    from {{ ref('fact_jira_issues') }}
    where
        project_key = 'OSHD'
        and ops_service_help_desk_subgroup = 'TechOps - Product Bug Reporting & Technical Operations Request'
        and issue_type not in (
            'FinTech - FinCrime - 2FA Reset',
            'FinTech - FinCrime - Background Checks',
            'FinTech - FinCrime - Fraud Incidents',
            'FinTech - FinCrime - Reviews',
            'FinTech - FinCrime - Reviews - Internal Only',
            'FinTech - FinCrime Reviews SOP',
            'SOP Test - FinTech',
            'Immigration and Mobility - POW',
            'Immigration and Mobility - Document Request',
            'Immigration and Mobility - Visa Requests',
            'Immigration and Mobility - Mobility Invoices'
        )
),

jira_slas as (
    select
        issue_id,
        sla_name,
        elapsed_time_business_hs_open,
        is_sla_breached
    from
        {{ ref('fact_jira_slas') }}
),

zd_by_created_at as (
    select
        date_trunc('week', created_at) as created_week,
        count(*) as zd_tickets_count,
        lead(count(*)) over (order by date_trunc('week', created_at) desc) as zd_tickets_count_previous_week
    from zd_tickets
        inner join date_range
    where
        zd_tickets.created_at >= date_range.start_date
        and zd_tickets.created_at < date_range.end_date
    group by 1
),

zd_by_solved_at as (
    select
        date_trunc('week', tickets.solved) as solved_week,
        round(median((tickets.first_reply_time_calendar_seconds / 60.0) / 60.0), 2) as zd_frt,
        round(lead(median((tickets.first_reply_time_calendar_seconds / 60.0) / 60.0)) over (order by date_trunc('week', tickets.solved) desc), 2)
            as zd_frt_previous_week,
        round(median((tickets.resolution_time_calendar_seconds / 60.0) / 60.0), 2) as zd_trt,
        round(lead(median((tickets.resolution_time_calendar_seconds / 60.0) / 60.0)) over (order by date_trunc('week', tickets.solved) desc), 2)
            as zd_trt_previous_week,
        round(100 - (
            1.00 * (count(distinct case when tickets.was_first_reply_time_sla_breached then tickets.ticket_id end))
            / nullif(count(distinct case when (tickets.first_reply_time_sla_instances > 0) then tickets.ticket_id end), 0) * 100
        ), 2) as zd_frt_adherence,
        round(lead(100 - (
            1.00 * (count(distinct case when tickets.was_first_reply_time_sla_breached then tickets.ticket_id end))
            / nullif(count(distinct case when (tickets.first_reply_time_sla_instances > 0) then tickets.ticket_id end), 0) * 100
        ))
            over (order by date_trunc('week', tickets.solved) desc), 2) as zd_frt_adherence_previous_week,
        round(100 - (
            1.00 * (coalesce(sum(tickets.next_reply_time_sla_breaches), 0))
            / nullif(coalesce(sum(tickets.next_reply_time_sla_instances), 0), 0) * 100
        ), 2) as zd_nrt_adherence,
        round(lead(100 - (
            1.00 * (coalesce(sum(tickets.next_reply_time_sla_breaches), 0))
            / nullif(coalesce(sum(tickets.next_reply_time_sla_instances), 0), 0) * 100
        ))
            over (order by date_trunc('week', tickets.solved) desc), 2) as zd_nrt_adherence_previous_week
    from zd_tickets as tickets
        inner join date_range
    where
        tickets.solved >= date_range.start_date
        and tickets.solved < date_range.end_date
        and tickets.status in ('closed', 'solved')
    group by 1
),

jira_by_created_at as (
    select
        date_trunc('week', created_at) as created_week,
        count(*) as jira_count,
        lead(count(*)) over (order by date_trunc('week', created_at) desc) as jira_count_previous_week,
        round((count(distinct case when ji.resolution = 'Declined' then case
            when (ji.resolution = 'Declined') = true then ji.issue_id
        end end)) * 1.0 / nullif((count(*)), 0), 4) as jira_pct_declined,
        round(lead(
            (count(distinct case when ji.resolution = 'Declined' then ji.issue_id end)) * 1.0
            / nullif(count(*), 0)
        ) over (order by date_trunc('week', created_at) desc), 4) as jira_pct_declined_previous_week,
        round((coalesce(sum(case
            when (ji.was_escalated = 'Escalated') = true then 1
            else 0
        end), 0)) * 1.0 / nullif((count(*)), 0), 4) as jira_pct_escalated,
        round(lead(
            (coalesce(sum(case when ji.was_escalated = 'Escalated' then 1 else 0 end), 0)) * 1.0
            / nullif(count(*), 0)
        ) over (order by date_trunc('week', created_at) desc), 4) as jira_pct_escalated_previous_week
    from
        jira_issues as ji
        inner join date_range
    where
        ji.created_at >= date_range.start_date
        and ji.created_at < date_range.end_date
    group by 1
),

jira_tpt as (
    select
        date_trunc('week', resolved_at) as solved_week,
        round(
            100 - 1.00 * (
                count(distinct case
                    when jira_slas.is_sla_breached = 'yes' then jira_slas.issue_id
                end)
            ) / nullif(count(concat(jira_slas.issue_id, jira_slas.sla_name)), 0) * 100, 2
        ) as jira_tpt_adherence,
        -- Calculate previous week's jira_tpt_adherence using LAG
        lag(
            round(
                100 - 1.00 * (
                    count(distinct case
                        when jira_slas.is_sla_breached = 'yes' then jira_slas.issue_id
                    end)
                ) / nullif(count(concat(jira_slas.issue_id, jira_slas.sla_name)), 0) * 100, 2
            ), 1
        ) over (order by date_trunc('week', resolved_at)) as jira_tpt_adherence_previous_week
    from
        jira_issues as ji
        inner join date_range
        left join
            jira_slas
                as jira_slas
            on ji.issue_id = jira_slas.issue_id
    where
        ji.resolved_at >= date_range.start_date
        and ji.resolved_at < date_range.end_date
        and jira_slas.sla_name in ('Total Processing Time')
        and (not (ji.was_escalated = 'Escalated') or (ji.was_escalated = 'Escalated') is null)
    group by 1
),

jira_trt as (
    select
        date_trunc('week', resolved_at) as solved_week,
        round(
            100 - 1.00 * (
                count(distinct case
                    when jira_slas.is_sla_breached = 'yes' then jira_slas.issue_id
                end)
            ) / nullif(count(concat(jira_slas.issue_id, jira_slas.sla_name)), 0) * 100, 2
        ) as jira_trt_adherence,
        -- Calculate previous week's jira_tpt_adherence using LAG
        lag(
            round(
                100 - 1.00 * (
                    count(distinct case
                        when jira_slas.is_sla_breached = 'yes' then jira_slas.issue_id
                    end)
                ) / nullif(count(concat(jira_slas.issue_id, jira_slas.sla_name)), 0) * 100, 2
            ), 1
        ) over (order by date_trunc('week', resolved_at)) as jira_trt_adherence_previous_week,
        round(median(jira_slas.elapsed_time_business_hs_open), 2) as jira_trt_median,
        round(
            lag(median(jira_slas.elapsed_time_business_hs_open)
            ) over (order by date_trunc('week', resolved_at)), 2
        ) as jira_trt_median_previous_week
    from
        jira_issues as ji
        inner join date_range
        left join
            jira_slas
                as jira_slas
            on ji.issue_id = jira_slas.issue_id
    where
        ji.resolved_at >= date_range.start_date
        and ji.resolved_at < date_range.end_date
        and jira_slas.sla_name in ('Total Resolution Time')
        and (not (ji.was_escalated = 'Escalated') or (ji.was_escalated = 'Escalated') is null)
    group by 1
),

jira_frt as (
    select
        date_trunc('week', resolved_at) as solved_week,
        round(
            100 - 1.00 * (
                count(distinct case
                    when jira_slas.is_sla_breached = 'yes' then jira_slas.issue_id
                end)
            ) / nullif(count(concat(jira_slas.issue_id, jira_slas.sla_name)), 0) * 100, 2
        ) as jira_frt_adherence,
        -- Calculate previous week's jira_tpt_adherence using LAG
        lag(
            round(
                100 - 1.00 * (
                    count(distinct case
                        when jira_slas.is_sla_breached = 'yes' then jira_slas.issue_id
                    end)
                ) / nullif(count(concat(jira_slas.issue_id, jira_slas.sla_name)), 0) * 100, 2
            ), 1
        ) over (order by date_trunc('week', resolved_at)) as jira_frt_adherence_previous_week,
        round(median(jira_slas.elapsed_time_business_hs_open), 2) as jira_frt_median,
        round(
            lag(median(jira_slas.elapsed_time_business_hs_open)
            ) over (order by date_trunc('week', resolved_at)), 2
        ) as jira_frt_median_previous_week,
        round(median(
            case
                when priority = 'Urgent' then jira_slas.elapsed_time_business_hs_open
            end
        ), 2) as jira_urgent_frt_median,
        round(lag(
            median(
                case
                    when priority = 'Urgent' then jira_slas.elapsed_time_business_hs_open
                end
            )
        ) over (order by date_trunc('week', resolved_at)), 2) as jira_urgent_frt_median_previous_week
    from
        jira_issues as ji
        inner join date_range
        left join
            jira_slas
                as jira_slas
            on ji.issue_id = jira_slas.issue_id
    where
        ji.resolved_at >= date_range.start_date
        and ji.resolved_at < date_range.end_date
        and jira_slas.sla_name in ('Time to first response')
        and (not (ji.was_escalated = 'Escalated') or (ji.was_escalated = 'Escalated') is null)
    group by 1
),

jira_top_3_domains as (
    select
        issue_domain,
        (not (ji.was_escalated = 'Escalated') or ji.was_escalated is null) as was_escalated,
        count(*) as jira_count,
        row_number() over (
            partition by (not (ji.was_escalated = 'Escalated') or ji.was_escalated is null)
            order by count(*) desc
        ) as rank,
        concat(cast(rank as string), ':', coalesce(issue_domain, 'null')) as ranked_issue_domain
    from
        jira_issues as ji
    where
        ji.created_at >= dateadd(week, -4, current_date)
        and ji.created_at < current_date
    group by
        issue_domain,
        (not (ji.was_escalated = 'Escalated') or ji.was_escalated is null)
),

jira_top_domains_agg as (
    select
        listagg(case when was_escalated = true then ranked_issue_domain end, ', ') within group (order by rank) as techops_top_domains,
        listagg(case when was_escalated = false then ranked_issue_domain end, ', ') within group (order by rank) as escalated_to_eng_top_domains
    from
        jira_top_3_domains
    where rank <= 3
),

final as (

    select
        zdc.created_week,
        zdc.zd_tickets_count,
        zdc.zd_tickets_count_previous_week,
        case
            when zdc.zd_tickets_count_previous_week = 0 then null
            else round(((zdc.zd_tickets_count - zdc.zd_tickets_count_previous_week) * 100.0) / zdc.zd_tickets_count_previous_week, 2)
        end as zd_tickets_count_variation,
        zds.zd_frt,
        zds.zd_frt_previous_week,
        case
            when zds.zd_frt_previous_week = 0 then null
            else round(
                ((zds.zd_frt - zds.zd_frt_previous_week) * 100.0)
                / zds.zd_frt_previous_week, 2
            )
        end as zd_frt_variation,
        zds.zd_trt,
        zds.zd_trt_previous_week,
        case
            when zds.zd_trt_previous_week = 0 then null
            else round(
                ((zds.zd_trt - zds.zd_trt_previous_week) * 100.0)
                / zds.zd_trt_previous_week, 2
            )
        end as zd_trt_variation,
        zds.zd_frt_adherence,
        zds.zd_frt_adherence_previous_week,
        case
            when zds.zd_frt_adherence_previous_week = 0 then null
            else round(
                ((zds.zd_frt_adherence - zds.zd_frt_adherence_previous_week) * 100.0)
                / zds.zd_frt_adherence_previous_week, 2
            )
        end as zd_frt_adherence_variation,
        zds.zd_nrt_adherence,
        zds.zd_nrt_adherence_previous_week,
        case
            when zds.zd_nrt_adherence_previous_week = 0 then null
            else round(
                ((zds.zd_nrt_adherence - zds.zd_nrt_adherence_previous_week) * 100.0)
                / zds.zd_nrt_adherence_previous_week, 2
            )
        end as zd_nrt_adherence_variation,
        jic.jira_count,
        jic.jira_count_previous_week,
        case
            when jic.jira_count_previous_week = 0 then null
            else round(((jic.jira_count - jic.jira_count_previous_week) * 100.0) / jic.jira_count_previous_week, 2)
        end as jira_count_variation,
        jic.jira_pct_declined,
        jic.jira_pct_declined_previous_week,
        case
            when jic.jira_pct_declined_previous_week = 0 then null
            else round(((jic.jira_pct_declined - jic.jira_pct_declined_previous_week) * 100.0) / jic.jira_pct_declined_previous_week, 2)
        end as jira_pct_declined_variation,
        jic.jira_pct_escalated,
        jic.jira_pct_escalated_previous_week,
        case
            when jic.jira_pct_escalated_previous_week = 0 then null
            else round(((jic.jira_pct_escalated - jic.jira_pct_escalated_previous_week) * 100.0) / jic.jira_pct_escalated_previous_week, 2)
        end as jira_pct_escalated_variation,
        jitpt.jira_tpt_adherence,
        jitpt.jira_tpt_adherence_previous_week,
        case
            when jitpt.jira_tpt_adherence_previous_week = 0 then null
            else round(((jitpt.jira_tpt_adherence - jitpt.jira_tpt_adherence_previous_week) * 100.0) / jitpt.jira_tpt_adherence_previous_week, 2)
        end as jira_tpt_variation,
        jitrt.jira_trt_median,
        jitrt.jira_trt_median_previous_week,
        case
            when jitrt.jira_trt_median_previous_week = 0 then null
            else round(((jitrt.jira_trt_median - jitrt.jira_trt_median_previous_week) * 100.0) / jitrt.jira_trt_median_previous_week, 2)
        end as jira_trt_median_variation,
        jifrt.jira_frt_median,
        jifrt.jira_frt_median_previous_week,
        case
            when jifrt.jira_frt_median_previous_week = 0 then null
            else round(((jifrt.jira_frt_median - jifrt.jira_frt_median_previous_week) * 100.0) / jifrt.jira_frt_median_previous_week, 2)
        end as jira_frt_median_variation,
        jifrt.jira_urgent_frt_median,
        jifrt.jira_urgent_frt_median_previous_week,
        case
            when jifrt.jira_urgent_frt_median_previous_week = 0 then null
            else
                round(
                    ((jifrt.jira_urgent_frt_median - jifrt.jira_urgent_frt_median_previous_week) * 100.0)
                    / jifrt.jira_urgent_frt_median_previous_week,
                    2
                )
        end as jira_urgent_frt_median_variation,
        jtop.techops_top_domains,
        jtop.escalated_to_eng_top_domains

    from zd_by_created_at as zdc
        left join zd_by_solved_at as zds on zdc.created_week = zds.solved_week
        left join jira_by_created_at as jic on zdc.created_week = jic.created_week
        left join jira_tpt as jitpt on zdc.created_week = jitpt.solved_week
        left join jira_trt as jitrt on zdc.created_week = jitrt.solved_week
        left join jira_frt as jifrt on zdc.created_week = jifrt.solved_week
        inner join jira_top_domains_agg as jtop
    where zdc.created_week = dateadd('week', -1, date_trunc('week', current_date()))
)

select
    ':earth_africa: *Weekly Performance Overview!* :earth_africa:' || '\n\n'
    || 'For more details check the <https://deel.cloud.looker.com/dashboards/4254|:looker: TechOps Weekly Reporting> dash.' || '\n\n'

    || ':zendesk: *Zendesk (Connectivity Team Only)*' || '\n'
    || '• Total Tickets: ' || zd_tickets_count || ' ('
    || case
        when zd_tickets_count_variation is null then 'N/A'
        else case
            when zd_tickets_count_variation > 0 then 'up '
            else 'down '
        end || abs(zd_tickets_count_variation) || '% from last week’s ' || zd_tickets_count_previous_week
    end || ')' || '\n'

    || '• Median First Response Time (H): ' || zd_frt || ' ('
    || case
        when zd_frt_variation is null then 'N/A'
        else case
            when zd_frt_variation > 0 then 'up '
            else 'down '
        end || abs(zd_frt_variation) || '% from last week’s ' || zd_frt_previous_week
    end || ')' || '\n'

    || '• Median Resolution Time (H): ' || zd_trt || ' ('
    || case
        when zd_trt_variation is null then 'N/A'
        else case
            when zd_trt_variation > 0 then 'up '
            else 'down '
        end || abs(zd_trt_variation) || '% from last week’s ' || zd_trt_previous_week
    end || ')' || '\n'

    || '• FRT SLA (24h Adherence): ' || zd_frt_adherence || '% ('
    || case
        when zd_frt_adherence_variation is null then 'N/A'
        else case
            when zd_frt_adherence_variation > 0 then 'up '
            else 'down '
        end || abs(zd_frt_adherence_variation) || '% from last week’s ' || zd_frt_adherence_previous_week
    end || ')' || '\n'

    || '• NRT SLA (24h Adherence): ' || zd_nrt_adherence || '% ('
    || case
        when zd_nrt_adherence_variation is null then 'N/A'
        else case
            when zd_nrt_adherence_variation > 0 then 'up '
            else 'down '
        end || abs(zd_nrt_adherence_variation) || '% from last week’s ' || zd_nrt_adherence_previous_week
    end || ')' || '\n\n\n'

    || ':jira-logo-2: *Jira (EOR and Platform Teams)*' || '\n'
    || '• Total Tickets: ' || jira_count || ' ('
    || case
        when jira_count_variation is null then 'N/A'
        else case
            when jira_count_variation > 0 then 'up '
            else 'down '
        end || abs(jira_count_variation) || '% from last week’s ' || jira_count_previous_week
    end || ')' || '\n'

    || '• TPT SLA Adherence: ' || jira_tpt_adherence || '% ('
    || case
        when jira_tpt_variation is null then 'N/A'
        else case
            when jira_tpt_variation > 0 then 'up '
            else 'down '
        end || abs(jira_tpt_variation) || '% from last week’s ' || jira_tpt_adherence_previous_week
    end || ')' || '\n'

    || '• Median First Response Time (H): ' || jira_frt_median || ' ('
    || case
        when jira_frt_median_variation is null then 'N/A'
        else case
            when jira_frt_median_variation > 0 then 'up '
            else 'down '
        end || abs(jira_frt_median_variation) || '% from last week’s ' || jira_frt_median_previous_week
    end || ')' || '\n'

    || '• Urgent Tickets Median FRT (M): ' || jira_urgent_frt_median || ' ('
    || case
        when jira_urgent_frt_median_variation is null then 'N/A'
        else case
            when jira_urgent_frt_median_variation > 0 then 'up '
            else 'down '
        end || abs(jira_urgent_frt_median_variation) || '% from last week’s ' || jira_urgent_frt_median_previous_week
    end || ')' || '\n'

    || '• Median Resolution Time (H): ' || jira_trt_median || ' ('
    || case
        when jira_trt_median_variation is null then 'N/A'
        else case
            when jira_trt_median_variation > 0 then 'up '
            else 'down '
        end || abs(jira_trt_median_variation) || '% from last week’s ' || jira_trt_median_previous_week
    end || ')' || '\n\n\n'

    || ':no_entry_sign: *Declined Tickets*' || '\n'
    || '• Decline Rate: ' || round(jira_pct_declined * 100, 2) || '% ('
    || case
        when jira_pct_declined_variation is null then 'N/A'
        else case
            when jira_pct_declined_variation > 0 then 'up '
            else 'down '
        end || abs(jira_pct_declined_variation) || '% from last week’s ' || round(jira_pct_declined_previous_week * 100, 2)
    end || '%)' || '\n\n'

    || ':escalated: *Escalations to L3*' || '\n'
    || '• Escalation Rate: ' || round(jira_pct_escalated * 100, 2) || '% ('
    || case
        when jira_pct_escalated_variation is null then 'N/A'
        else case
            when jira_pct_escalated_variation > 0 then 'up '
            else 'down '
        end || abs(jira_pct_escalated_variation) || '% from last week’s ' || round(jira_pct_escalated_previous_week * 100, 2)
    end || '%)' || '\n\n'

    || ':mag: *Top 3 Issue Domains*' || '\n'
    || 'TechOps:' || '\n'
    || coalesce(replace(techops_top_domains, ',', '\n'), 'No Domains') || '\n'
    || 'Platform Engineering:' || '\n'
    || coalesce(replace(escalated_to_eng_top_domains, ',', '\n'), 'No Domains') as message
from final
