## iMKT

A bit on [iMKT](https://imkt.uab.cat)

- First, the R implementation is slightly different (see Extended MKT and relevant R functions)
- Sometimes asymptotic alpha doesn't work online but works in the R package. That is because when asymptotic alpha doesn't work, it falls on linear alpha, but does so only in the R package.
- Asymptotic alpha doesn't work with "0"s in the sfs so you might have to change it for selfers (see the code)
- After creating the necessary files, try also online if needed. As stated R package and online is not the same