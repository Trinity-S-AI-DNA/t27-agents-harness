# t27c: the comptime branch budget

When `t27c test-report` says BLOCKED with `evaluation exceeded 1000 backwards branches`,
a comptime evaluation in the lowered Zig ran more than 1000 loop back-edges. Two things
cause it in a spec:

1. An `invariant` block lowers to an explicit `comptime { ... }`; everything it calls is
   evaluated at compile time against the full interpreter budget.
2. A runtime `test` whose arguments are all comptime-known (module consts, string
   literals, literal byte counts) is constant-folded through the same interpreter.

## Budget arithmetic

Per comptime evaluation, cumulative: a scan position that fails a first-byte compare costs
about one back-edge; a matching entry costs about one per byte. "Find every list entry,
each rescanned from 0" over a 130-byte body with nine entries is roughly 1200 back-edges
and fails; the same body in one ordered pass is roughly 260 and passes.

## Diagnosis

`t27c gen <spec>` prints the lowered Zig to stdout. The error names a line and column;
read that function in the printout. `comptime {` blocks are invariants; the rest are
functions and tests.

## Recipe: ordered containment

Require each list entry after the previous one, with one cursor that never moves back.
One pass over the buffer, no per-entry rescans:

```
pub fn find_from(list: []const u8, li: usize, len: usize, buf: []const u8, n: usize, from: usize) usize {
    var i : usize = from;
    while (i < n) {
        if (entry_at(list, li, len, buf, n, i)) { return i + len; }
        i += 1;
    }
    return n + 1;
}

pub fn has_all_ordered(list: []const u8, buf: []const u8, n: usize) -> bool {
    var c : usize = 0;
    var li : usize = 0;
    while (list[li] != 36) {
        const len : usize = entry_len(list, li);
        c = find_from(list, li, len, buf, n, c);
        if (c > n) { return false; }
        li += len;
        if (list[li] == 44) { li += 1; }
    }
    return true;
}
```

Where the entry helpers themselves come from `use policy::issue_shape::entry_at;` /
`entry_len` (DRY: do not copy those bodies). Keep invariants to
`count_entries(<list>) == k` style pins; keep every scan in a `test`.
