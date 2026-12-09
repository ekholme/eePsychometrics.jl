
function cronbach_alpha(X::AbstractMatrix{<:Real})
    k = size(X, 2)

    k < 2 && throw(ArgumentError("Cronbach's alpha requires at least 2 items (columns)"))

    totals = total_scores(X)
    var_total = var(totals)
    iszero(var_total) && return NaN

    sum_item_vars = sum(var, eachcol(X))

    α = (k / (k - 1)) * (1 - sum_item_vars/var_total)

    return α
end

function kr20(X::AbstractMatrix{Bool})
    n, k = size(X)

    k < 2 && throw(ArgumentError("KR-20 requires at least 2 items (columns)"))
    n < 2 && throw(ArgumentError("KR-20 requires at least 2 respondents (rows)"))

    v = var(total_scores(X))
    iszero(v) && return NaN

    p = vec(mean(X; dims=1))
    pq_sum = sum(pj -> pj * (1.0 - pj), p)

    return (k / (k-1)) * (1 - (pq_sum / v))

end