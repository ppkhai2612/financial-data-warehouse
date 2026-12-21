{% macro bigint_safe_cast_dict(columns_map) %}

    {#
    Apply bigint_safe_cast to multiple JSON fields at once.
    - Converts empty string to NULL
    - Rounds numeric values before casting

    Args:
        columns_map (dict): Mapping between JSON extraction expressions and aliases.
    
    Example:
        {{ bigint_safe_cast_dict({
            "elem->>'totalAssets'": "total_assets",
            "elem->>'netIncome'": "net_income"
        }) }}
    #}

    {%- for col, alias in columns_map.items() %}

        ROUND(NULLIF( ({{ col }}), '' )::NUMERIC, 0)::BIGINT AS {{ alias }}

        {%- if not loop.last %}
        ,
        {% endif -%}

    {%- endfor %}

{% endmacro %}