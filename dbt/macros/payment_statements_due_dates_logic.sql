{% macro payment_statements_due_dates_logic(issued_at, invoice_due_date, child_due_date, organization_payment_terms_id)%}

 case
            -- PS has netX terms included in due_date prior to netX update
            when {{ issued_at }} <= '2024-12-18' and {{ organization_payment_terms_id }} is not null then {{ invoice_due_date }}
            -- When PS has no netX payment terms (prior to netX update), we take the min child due_date
            when {{ issued_at }}::date <= '2024-12-18' and {{ organization_payment_terms_id }} is null then {{ child_due_date }}
            -- After netX update to child invoices, PS due_date is not filled, and thus we take child_invoice due_date
            when {{ issued_at }}::date >= '2024-12-19' then {{ child_due_date }}
            end
            

{% endmacro %}