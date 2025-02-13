{% macro child_invoices_due_date_logic(issue_date, due_date, netx_days_until_payment_due)%}

 iff( {{ issue_date }} <= '2024-12-18', dateadd('day', coalesce({{ netx_days_until_payment_due }}, 0), {{ due_date }}), {{ due_date }})

{% endmacro %}