
"""
    total_scores(X::AbstractMatrix{Bool})

Calculate the total test score for each examinee across all items.

# Arguments
- `X::AbstractMatrix{Bool}`: An ``N \\times M`` binary response matrix where rows correspond to examinees and columns correspond to items.

# Returns
- An ``N \\times 1`` array containing the sum of correct responses for each examinee.
"""
function total_scores(X::AbstractMatrix{Bool})
    return sum(X, dims=2)
end

"""
    mean_scores(X::AbstractMatrix{Bool})

Calculate the mean score (proportion correct) for each examinee across all items.

# Arguments
- `X::AbstractMatrix{Bool}`: An ``N \\times M`` binary response matrix where rows correspond to examinees and columns correspond to items.

# Returns
- An ``N \\times 1`` array containing the proportion of correct responses for each examinee.
"""
function mean_scores(X::AbstractMatrix{Bool})
    return mean(X, dims=2)
end

"""
    mean_score(X::Vector{Int})

Compute the mean score for a vector of integer responses, verifying that elements are binary (0 or 1).

# Arguments
- `X::Vector{Int}`: A vector containing binary response scores.

# Returns
- `Float64`: The proportion of correct responses.
"""
function mean_score(X::Vector{Int})
    length(setdiff([0, 1]), unique(X)) == 0 || throw(ArgumentError(X, "X must contain only binary data"))
    return mean(X)
end

"""
    ctt_item_difficulty(X::AbstractMatrix{Bool})
    ctt_item_difficulty(X::Union{Vector{Int}, BitVector})

Compute Classical Test Theory (CTT) item difficulty (p-value), defined as the proportion
of examinees who answered the item correctly.

# Arguments
- `X`: Either an ``N \\times M`` `AbstractMatrix{Bool}` of examinee responses, or a 1D vector (`BitVector` or `Vector{Int}`) representing responses to a single item.

# Returns
- A ``1 \\times M`` matrix when given a `AbstractMatrix{Bool}`, or a scalar `Float64` when given a vector.
"""
function ctt_item_difficulty(X::AbstractMatrix{Bool})
    return mean(X, dims=1)
end

function ctt_item_difficulty(X::Vector{Int})
    return mean_score(X)
end

function ctt_item_difficulty(X::BitVector)
    return mean(X)
end

"""
    ctt_item_discrimination(X::AbstractMatrix{Bool})

Calculate CTT item discrimination indices using corrected item-total point-biserial correlations.
The total score used for each item excludes that item's score to avoid spurious inflation.

# Arguments
- `X::AbstractMatrix{Bool}`: An ``N \\times M`` binary response matrix where rows correspond to examinees and columns correspond to items.

# Returns
- `Vector{Float64}`: A vector of length ``M`` containing discrimination values for each item. Items with zero variance or all 0s / all 1s return `NaN`.
"""
function ctt_item_discrimination(X::AbstractMatrix{Bool})
    n, m = size(X)

    ret = Vector{Float64}(undef, m)

    totals = vec(total_scores(X))

    for (i, y) in enumerate(eachcol(X))
        r = totals .- y

        p = mean(y)

        σ = std(r, corrected=false)

        if p <= 0 || p >= 1 || σ == 0
            ret[i] = NaN
            continue
        end

        inds = Bool.(y)
        x_1 = mean(r[inds])
        x_0 = mean(r[.!inds])

        ret[i] = ((x_1 - x_0) / σ) * √(p * (1 - p))
    end

    return ret
end