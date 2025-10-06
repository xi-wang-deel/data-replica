{% macro generate_contract_type_group(column_name) %}
        case
            when lower({{ column_name }}) in ('payg_milestones', 'milestones') then 'milestone'
            when lower({{ column_name }}) = 'ongoing_time_based' then 'fixed'
            when lower({{ column_name }}) in ('pay_as_you_go_time_based', 'payg_tasks') then 'payg'
            when lower({{ column_name }}) = 'eor' then 'eor'
            when lower({{ column_name }}) = 'hris_direct_employee' then 'hris'
            when lower({{ column_name }}) = 'contractor_outside_deel' then 'cmod'
            when lower({{ column_name }}) = 'global_payroll' then 'gp'
            when lower({{ column_name }}) = 'peo' then 'peo'
            when lower({{ column_name }}) = 'commission' then 'commission'
        end
{% endmacro %}
