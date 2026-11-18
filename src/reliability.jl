
function cronbach_alpha(X::AbstractMatrix{<:Real})
    k = size(X, 2)

    k < 2 && throw(Base.Argument("Cronbach's alpha requires at least 2 items (columns)"))

    totals = total_scores(X)
    var_total = var(totals)
    iszero(var_total) && return NaN

    sum_item_vars = sum(var, eachcol(X))

    α = (k / (k - 1)) * (1 - sum_item_vars/var_total)

    return α
end