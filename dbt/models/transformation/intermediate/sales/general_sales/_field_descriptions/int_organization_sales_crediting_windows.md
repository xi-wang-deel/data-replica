# int_organization_sales_crediting_windows

{% docs int_organization_sales_crediting_windows__organization_id %}
Admin organization ID
{% enddocs %}

{% docs int_organization_sales_crediting_windows__account_id %}
Salesforce Account ID
{% enddocs %}

{% docs int_organization_sales_crediting_windows__account_owner_segment %}
The segment of the user who owns the SF account e.g. ENT, MM, SMB etc
{% enddocs %}

{% docs int_organization_sales_crediting_windows__st_window_length_days %}
The standard crediting window length as determined by the account owner team and segment plus the salesforce_crediting_exception_days 
{% enddocs %}

{% docs int_organization_sales_crediting_windows__ic_window_length_days %}
The IC specific crediting window length as determined by the account owner team and segment plus the salesforce_crediting_exception_days. In order to encourage sales to sell more IC there is a longer crediting window for IC that starts from the date of the invoice paid if IC is the first product purchased. If there is another prdouct purchased after this date but within the ic crediting window then the standard crediting window kicks in. This means there could be a very long crediting window for the slaes team to be credited in
{% enddocs %}

{% docs int_organization_sales_crediting_windows__sf_crediting_window_exception_days %}
The number of exception days added to the account in Salesforce. This is handled by revops
{% enddocs %}

{% docs int_organization_sales_crediting_windows__all_crediting_window_start_date %}
The crediting window start for all products before the new logic for IC was brought in (1st August 2024)
{% enddocs %}

{% docs int_organization_sales_crediting_windows__ic_crediting_window_start_date %}
The start of the crediting window when IC is the first product purhcased by an organization, after 1st August 2024
{% enddocs %}

{% docs int_organization_sales_crediting_windows__non_ic_crediting_window_start %}
The start of the crediting window when IC is NOT the first product purhcased by an organization, after 1st August 2024
{% enddocs %}

{% docs int_organization_sales_crediting_windows__all_crediting_window_end %}
The crediting window end for all products before the new logic for IC was brought in (1st August 2024). Calculated by adding the standard crediting window length to all_crediting_window_start
{% enddocs %}

{% docs int_organization_sales_crediting_windows__ic_crediting_window_end %}
The end of the crediting window when IC is the first product purhcased by an organization, after 1st August 2024. Calculated by adding the ic crediting window length plus SF exception days to the ic_crediting_window_start
{% enddocs %}

{% docs int_organization_sales_crediting_windows__non_ic_crediting_window_end %}
The end of the crediting window when IC is NOT the first product purhcased by an organization, after 1st August 2024. Calculated by adding the standard crediting window length plus SF exception days to the non_ic_crediting_window_start
{% enddocs %}

{% docs int_organization_sales_crediting_windows__crediting_window_start %}
Logic to calculate the crediting window to use in downstream tables. If the date is < 01/08/2024 then use the all crediting window start, if there's a ic_crediting_window_start < non_ic_crediting_window_start then use that, otherwise the non_ic_crediting_window_start
{% enddocs %}

{% docs int_organization_sales_crediting_windows__crediting_window_end %}
Logic to calculate the crediting window to use in downstream tables. If the date is < 01/08/2024 then use the all_crediting_window_end, if there's a non_ic_crediting_window_start < ic_crediting_window_end then start the crediting window again and use the non_ic_crediting_window_end otherwise use the ic_crediting_window_end
{% enddocs %}

{% docs int_organization_sales_crediting_windows__crediting_window_end_original %}
This field is used by revops for their case flows within Salesforce. They want the crediting window end without the SF exception days added
{% enddocs %}

{% docs int_organization_sales_crediting_windows__gp_crediting_window_start_date %}
The start of the GP-specific crediting window that is used for SCs ARR crediting. Starts at the first GLOABL_PAYROLL_FEE invoice type payment
{% enddocs %}

{% docs int_organization_sales_crediting_windows__gp_crediting_window_end_date %}
The end of the GP-specific crediting window, its length is determined by RevOps (currently 365 days)
{% enddocs %}

{% docs int_organization_sales_crediting_windows__eng_crediting_window_start_date %}
The start of the Engage-specific crediting window that is used for SCs ARR crediting. Starts at the first ENGAGE_PLUGINS invoice type payment
{% enddocs %}

{% docs int_organization_sales_crediting_windows__eng_crediting_window_end_date %}
The end of the Engage-specific crediting window, its length is determined by RevOps (currently 365 days)
{% enddocs %}

{% docs int_organization_sales_crediting_windows__deelhr_crediting_window_start_date %}
The start of the DeelHR-specific crediting window that is used for SCs ARR crediting. Starts at the first DeelHR invoice types payment
{% enddocs %}

{% docs int_organization_sales_crediting_windows__deelhr_crediting_window_end_date %}
The end of the DeelHR-specific crediting window, its length is determined by RevOps
{% enddocs %}


{% docs int_organization_sales_crediting_windows__non_ic_bc_crediting_window_start_date %}
The end of the crediting window when IC is NOT the first product purhcased by an organization, after 1st August 2024.
{% enddocs %}
