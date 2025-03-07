-- dim_deel_terminations
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}

with final as (
    select distinct
        worker_id,
        termination_end_date as end_date,
        case
            -- Mapping only the values that need to be transformed
            when termination_reason = 'gross misconduct' then 'Gross Misconduct'
            when termination_reason = 'Terminated at contractor''s request' then 'Mutual Consent'
            when termination_reason = 'accepted not started (ans)' then 'Job Abandonment'
            when termination_reason = 'Assignment Ended (Interns)' then 'End of Contract'
            when termination_reason = 'Employee found another job' then 'Career Advancement'
            when termination_reason = 'Status Change' then 'Personal Reasons/Not Declared'
            when termination_reason = 'Contractor has resigned' then 'Personal Reasons/Not Declared'
            when termination_reason = 'Found another position' then 'Career Advancement'
            when termination_reason = 'Reorganization, downsizing, budget reasons, or reduction in workforce' then 'Reduction in Workforce'
            when termination_reason = 'Role Elimination' then 'Role elimination'

            -- For all other values, keep the original value
            else termination_reason
        end as termination_reason,
        coalesce(termination_impact, 'Non-regrettable') as termination_impact,
        case
            when termination_reason in (
                'Unsatisfactory Performance',
                'Performance',
                'Misfit to Role Requirements',
                'Position Elimination',
                'Role Elimination',
                'Gross Misconduct',
                'Work-Related',
                'Performance Issues',
                'End of Contract',
                'Long Term Absence',
                'Project has come to an end',
                'Terminated at contractor''s request',
                'Employee Project Ended',
                'Death',
                'gross misconduct',
                'Reorganization, downsizing, budget reasons, or reduction in workforce',
                'Assignment Ended (Interns)'
            ) then 'INVOLUNTARY'

            when termination_reason in (
                'Contractor has resigned',
                'Career Advancement',
                'Personal Reasons / Not Declared',
                'Personal Reasons/Not Declared',
                'Dissatisfied with Role',
                'Dissatisfied with Compensation',
                'Other Opportunity',
                'Personal',
                'Employee Found Another Job',
                'Employee found another job',
                'Other',
                'mutual seperation',
                'Employee Left Role for Personal Reasons',
                'Employee Not Happy With The Role',
                'Career Change',
                'Employee Not Happy With Deel',
                'Employee Not Happy With Company Culture',
                'Job Abandonment',
                'Employee Is Moving To Another Country',
                'Relocation',
                'Compensation',
                'Employee Left Role For Personal Matters',
                'Retirement',
                'Lack of flexibility to manage my work and personal',
                'Medical',
                'Well-being',
                'Found another position',
                'Not happy with rate',
                'Mutual Consent',
                'Status Change',
                'Contractor is moving to an employee',
                $$Dissatisfied with Deel's benefits$$,
                $$Dissatisfied with Deel's culture and values$$,
                'accepted not started (ans)'
            ) then 'VOLUNTARY'

            else 'VOLUNTARY'
        end as termination_type
    from {{ ref('dim_deel_employees_hris_cleaned') }}
)

select * from final
where termination_reason is not null
