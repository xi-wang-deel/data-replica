-- int_payroll_cycle_documents.sql

{{
  config(
    materialized = 'incremental',
    incremental_strategy='delete+insert',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily'],
    transient = false,
    on_schema_change = 'fail'
  )
}}

{%- set list_ctes = [
    'payroll_package_docs',
    'customer_deliverable_docs',
    'client_payroll_docs',
    'deel_g2n_docs',
    'payout_package_docs'
    ]
-%}

{%- set payroll_package_docs = dbt_utils.get_column_values(
    table=ref('int_payroll_package_enriched'),
    where="package_type != 'gpCustomerDeliverable'",
    column='package_type')
-%}

{%- set payout_packages = [
    'PEO_LIABILITIES',
    'GP_LIABILITIES',
    'EOR_LIABILITIES',
    'GP_SALARY',
    'EOR_SALARY',
    'GP_BENEFITS',
    'EOR_BENEFITS',
    'GP_OFFCYCLE',
    'EOR_OFFCYCLE',
    'CORPORATE_LIABILITIES'
    ]
-%}

with last_payroll_package_docs as (
    select package.*
    from {{ ref('int_payroll_package_enriched') }} as package
        inner join {{ ref('int_payroll_events') }} as pe
            on
                package.payroll_event_external_id = pe.payroll_event_id
                and package.payroll_event_external_version = pe.payroll_current_version
    where package.deleted_at is null
),

payroll_package_docs as (
    select
        payroll_event_external_id,
        payroll_package_id::string as data_source_document_id,
        'public.payroll_package' as data_source,
        'Payroll Package' || ' - ' || package_type as document_type,
        file as file_name,
        uploader_id::string as uploader_id,
        created_at
    from last_payroll_package_docs
    where
        package_type in (
            {% for docs in payroll_package_docs %}
                '{{ docs }}' {% if not loop.last %},{% endif %}
            {% endfor %}
        )
),

customer_deliverable_docs as (
    select
        pp.payroll_event_external_id,
        pp.payroll_package_id::string as data_source_document_id,
        'public.payroll_package' as data_source,
        'Customer Deliverables' || ' - ' || cdd.label as document_type,
        pp.file as file_name,
        pp.uploader_id::string as uploader_id,
        pp.created_at
    from last_payroll_package_docs as pp
        inner join {{ ref('stg_deel_public__customer_deliverables') }} as cd
            on pp.customer_deliverable_id = cd.customer_deliverable_id
        inner join {{ ref('stg_deel_public__customer_deliverable_document_types') }} as cdd
            on cd.document_type_id = cdd.customer_deliverable_document_type_id
    where pp.package_type = 'gpCustomerDeliverable'
),

client_payroll_docs as (
    select
        payroll_event_external_id,
        client_payroll_input_file_id::string as data_source_document_id,
        'public.client_payroll_input_file' as data_source,
        'Client Payroll Report' as document_type,
        file_name,
        uploader_id::string as uploader_id,
        created_at
    from {{ ref('stg_deel_public__client_payroll_input_file') }}
    where deleted_at is null
),

deel_g2n_docs as (
    select
        payroll_event_external_id,
        g2n_report_id::string as data_source_document_id,
        'public.g2n_report' as data_source,
        'Deel G2N' as document_type,
        null as file_name,
        null as uploader_id,
        g2n_created_at as created_at
    from {{ ref('int_g2n_reports') }}
    where g2n_deleted_at is null
),

payout_package_docs as (
    select
        payroll_event_id,
        payout_package_id::string as data_source_document_id,
        'employment.payout_packages' as data_source,
        'Payout Package' || ' - ' || payout_type as document_type,
        null as file_name,
        null as uploader_id,
        created_at
    from {{ ref('stg_deel_employment__payout_packages') }}
    where
        deleted_at is null
        and payout_type in (
            {% for docs in payout_packages %}
                '{{ docs }}' {% if not loop.last %},{% endif %}
            {% endfor %}
        )
),

unioned as (
    {% for cte in list_ctes %}

        select *
        from {{ cte }}

        {% if is_incremental() %} --noqa
            where created_at::date >= (
                select max(created_at)
                from {{ this }}
            ) --noqa
        {% endif %} --noqa

        {% if not loop.last %}
            union all
        {% endif %}

    {% endfor %}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['payroll_event_external_id', 'data_source_document_id']) }} as unique_key,
        payroll_event_external_id,
        data_source_document_id,
        uploader_id,

        -- Strings
        data_source,
        document_type,
        file_name,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at
        -- Semi-structured data
    from unioned
)

select *
from final
