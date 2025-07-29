# int_fintech_credit_notes

{% docs int_fintech_credit_notes__is_credit_note_without_parent %}
Indicates if the credit note does not have a parent document.
{% enddocs %}

{% docs int_fintech_credit_notes__is_currency_consistent %}
Checks whether the currency is consistent across related records.
{% enddocs %}

{% docs int_fintech_credit_notes__is_parent_ok %}
Validates if the parent document reference is correct.
{% enddocs %}

{% docs int_fintech_credit_notes__cn_child_type %}
Checks whether there are many or one credit notes to one child invoice
{% enddocs %}

{% docs int_fintech_credit_notes__is_child_credit_note_amount_consistent %}
Checks if the amount on the child record matches the corresponding credit note amount, in LC
{% enddocs %}

{% docs int_fintech_credit_notes__is_child_credit_note_amount_consistent_usd %}
Checks if the amount on the child record matches the corresponding credit note amount, in USD
{% enddocs %}

{% docs int_fintech_credit_notes__has_amount_consistent_only_lc %}
Checks if is_child_credit_note_amount_consistent = true and is_child_credit_note_amount_consistent_usd = false
Usually due to FX.
{% enddocs %}