{% macro sqlserver__generate_series(upper_bound) %}

    {% set n = dbt_utils.get_powers_of_two(upper_bound) %}

    select generated_number
    from (
        select
        {% for i in range(n) %}
            p{{ i }}.generated_number * power(2, {{ i }}){% if not loop.last %} + {% endif %}
        {% endfor %}
            + 1
            as generated_number
        from
        {% for i in range(n) %}
            (select 0 as generated_number union all select 1) as p{{ i }}{% if not loop.last %} cross join {% endif %}
        {% endfor %}
    ) as unioned
    where generated_number <= {{ upper_bound }}

{% endmacro %}
