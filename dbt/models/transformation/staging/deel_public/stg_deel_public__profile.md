{% docs stg_deel_public__contract__profile_id %}
From raw.deel_public.profile
{% enddocs %}

{% docs stg_deel_public__contract__email %}
(from prod) '<code><b>SENSITIVE</b></code> user email address (not being used anymore)' (but still seems to be populated)
{% enddocs %}

{% docs stg_deel_public__contract__name %}
(from prod) '<code><b>SENSITIVE</b></code> generated full name'
{% enddocs %}

{% docs stg_deel_public__contract__first_name %}
First part of 'name'; up until first whitespace
{% enddocs %}

{% docs stg_deel_public__contract__timezone %}
(from prod) 'selected timezone of user, will be used for generated invoices'
{% enddocs %}

{% docs stg_deel_public__contract__has_company %}
The user has an associated company; ie the column 'company' in source data is not null
{% enddocs %}

{% docs stg_deel_public__contract__city %}
The user's city
{% enddocs %}

{% docs stg_deel_public__contract__employee %}
Reference to EMS employee id
{% enddocs %}

{% docs stg_deel_public__contract__country_code_iso2 %}
The user's country
{% enddocs %}

{% docs stg_deel_public__contract__last_login_time %}
Timestamp of last login attempt
{% enddocs %}