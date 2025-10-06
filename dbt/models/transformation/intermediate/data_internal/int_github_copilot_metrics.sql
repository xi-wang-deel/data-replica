-- int_github_copilot_metrics.sql

{{
  config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily', 'data_internal']
)
}}

with copilot as (
    select * from {{ ref('stg_api__github_copilot_metrics') }}
),

-- Unnest the completions JSON and aggregate by date
completions as (
    select
        copilot.date,
        sum(lang.value:total_code_suggestions::int) as code_suggestions,
        sum(lang.value:total_code_acceptances::int) as code_acceptances,
        sum(lang.value:total_code_lines_suggested::int) as lines_suggested,
        sum(lang.value:total_code_lines_accepted::int) as lines_accepted
    from copilot,
        lateral flatten(input => copilot.ide_code_completions_editors) as editor,
        lateral flatten(input => editor.value:models) as model,
        lateral flatten(input => model.value:languages) as lang
    group by
        1
),

-- Unnest the chat JSON and aggregate by date
chat as (
    select
        copilot.date,
        sum(model.value:total_chats::int) as total_chats,
        sum(model.value:total_chat_insertion_events::int) as chat_insertion_events,
        sum(model.value:total_chat_copy_events::int) as chat_copy_events
    from copilot,
        lateral flatten(input => copilot.ide_chat_editors) as editor,
        lateral flatten(input => editor.value:models) as model
    group by
        1
),

-- Unnest the dotcom chat JSON and aggregate by date
dotcom_chat as (
    select
        copilot.date,
        sum(model.value:total_chats::int) as total_dotcom_chats
    from copilot,
        lateral flatten(input => copilot.dotcom_chat_models) as model
    group by 1
),

-- Unnest the PR summaries JSON and aggregate by date
pr_summaries as (
    select
        copilot.date,
        sum(prs.value:models[0]:total_pr_summaries_created::int::string) as pr_summaries_created
    from copilot,
        lateral flatten(input => copilot.dotcom_pr_repositories) as prs
    group by 1

),

-- Assumption for number of lines per chat insertion/copy event. POC @Aviv
{% set lines_per_chat_insertion = 30 %}

-- Join all the unnested tables
aggregated as (
    select
        copilot.date as date,

        -- IDE Code Completions metrics
        copilot.ide_code_completions_engaged_users as code_completions_engaged_users,
        completions.code_suggestions as completions_code_suggestions,
        completions.code_acceptances as completions_code_acceptances,
        completions.lines_suggested as completions_lines_suggested,
        completions.lines_accepted as completions_lines_accepted,

        -- IDE Chat metrics
        copilot.ide_chat_engaged_users as chat_engaged_users,
        chat.total_chats,
        chat.chat_insertion_events,
        chat.chat_copy_events,
        (coalesce(chat.chat_insertion_events, 0) + coalesce(chat.chat_copy_events, 0)) * {{ lines_per_chat_insertion }} as chat_lines_accepted,

        -- GitHub.com Chat metrics
        copilot.dotcom_chat_engaged_users as dotcom_chat_engaged_users,
        dotcom_chat.total_dotcom_chats,

        -- Github.com PR Reviews/Summaries
        copilot.dotcom_pr_engaged_users as pr_engaged_users,
        pr_summaries.pr_summaries_created,

        -- Overall metrics
        copilot.total_active_users,
        copilot.total_engaged_users,
        (coalesce(chat.chat_insertion_events, 0) + coalesce(chat.chat_copy_events, 0)) * {{ lines_per_chat_insertion }}
        + coalesce(completions.lines_accepted, 0) as total_lines_accepted

    from copilot
        left join completions on copilot.date = completions.date
        left join chat on copilot.date = chat.date
        left join dotcom_chat on copilot.date = dotcom_chat.date
        left join pr_summaries on copilot.date = pr_summaries.date
)

select * from aggregated
