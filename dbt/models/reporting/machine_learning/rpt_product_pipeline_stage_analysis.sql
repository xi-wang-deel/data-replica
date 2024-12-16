-- rpt_product_pipeline_stage_analysis.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['weekly'],
    persist_docs={"relation": true, "columns": true}
) }}

{% set analysis_interval = 6 %}

{% set stages = [('Pre-Qualification', 'pre_qualification'),
    ('Sales Qualified', 'sales_qualified'), ('Evaluation', 'evaluation'),
    ('Proposal \\\ Negotiation', 'proposal_negotiation'), ('Mutual Agreement', 'mutual_agreement'),
    ('Onboarding', 'onboarding'), ('Closed Won', 'closed_won')] %}

with stage_tracking as (
    select
        isod.opportunity_id,
        so.opportunity_owner_region,
        trim(p.value::string) as product_code,
        so.opportunity_type,
        {% for stage in stages %}
            max(case when isod.stage_name = '{{ stage.0 }}' then 1 else 0 end) as reached_{{ stage.1 }},
            min(case when isod.stage_name = '{{ stage.0 }}' then isod.partition_date end) as reached_{{ stage.1 }}_date,
        {% endfor %}
        max(so.opportunity_close_date) as opportunity_close_date
    from
        {{ ref('int_salesforce_opportunities_daily') }} as isod
        inner join {{ ref('salesforce_opportunities') }} as so
            on isod.opportunity_id = so.opportunity_id
        inner join lateral flatten(input => split(so.product_code_list, '|')) as p
    where
        so.sales_qualified_date >= dateadd('month', -10, date_trunc('month', current_date()))
        and so.sales_qualified_date <= dateadd('month', -7, date_trunc('month', current_date()))
        and so.opportunity_type in ('Existing Business', 'New Business')
    group by all
),

durations as (
    select
        {% for i in range(stages | length - 1) %}
            {% set stage = stages[i] %}
            {% set n_stage = stages[i + 1] %}
            avg(datediff('day', reached_{{ stage.1 }}_date, reached_{{ n_stage.1 }}_date)) as days_{{ stage.1 }}_to_{{ n_stage.1 }},
        {% endfor %}
        {% for i in range(stages | length - 3) %}
            {% set stage = stages[i] %}
            avg(datediff('day', reached_{{ stage.1 }}_date, reached_onboarding_date)) as days_{{ stage.1 }}_to_onboarding,
        {% endfor %}
        {% for i in range(stages | length - 2) %}
            {% set stage = stages[i] %}
            avg(datediff('day', reached_{{ stage.1 }}_date, reached_closed_won_date)) as days_{{ stage.1 }}_to_closed_won,
        {% endfor %}
        product_code,
        opportunity_type
    from stage_tracking
    group by all
),

winrates as (
    select
        product_code,
        opportunity_type,
        count(*) as total_opportunities,
        {% for stage in stages %}
            {% if not loop.last %}
                count(case
                    when
                        reached_{{ stage.1 }} = 1
                        and reached_closed_won = 1
                        and opportunity_close_date > reached_{{ stage.1 }}_date
                        and opportunity_close_date <= dateadd('month', {{ analysis_interval }}, reached_{{ stage.1 }}_date)
                        then opportunity_id
                end) as closed_won_{{ stage.1 }}_after_interval,
                closed_won_{{ stage.1 }}_after_interval
                / nullif(count(case when reached_{{ stage.1 }} = 1 then opportunity_id end), 0) as {{ stage.1 }}_closed_won_ratio,
            {% endif %}
        {% endfor %}
        1 as closed_won_closed_won_ratio
    from
        stage_tracking
    where
        opportunity_owner_region in ('AMS', 'APAC', 'EMEA', 'BRAZIL')
    group by all
),

final as (
    select
        {% for stage in stages %}
            {% if not loop.last %}
                w.{{ stage.1 }}_closed_won_ratio,
            {% endif %}
        {% endfor %}
        {% for i in range(stages | length - 1) %}
            {% set stage = stages[i] %}
            {% set n_stage = stages[i + 1] %}
            d.days_{{ stage.1 }}_to_{{ n_stage.1 }},
        {% endfor %}
        {% for i in range(stages | length - 3) %}
            {% set stage = stages[i] %}
            d.days_{{ stage.1 }}_to_onboarding,
        {% endfor %}
        {% for i in range(stages | length - 2) %}
            {% set stage = stages[i] %}
            d.days_{{ stage.1 }}_to_closed_won,
        {% endfor %}
        w.product_code,
        w.opportunity_type,
        w.total_opportunities
    from winrates as w
        left join durations as d
            on
                w.product_code = d.product_code
                and w.opportunity_type = d.opportunity_type
)

select *
from
    final
