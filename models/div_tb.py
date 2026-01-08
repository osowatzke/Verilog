import numpy as np

num = np.int32(-8)
den = np.int32(-4)

print(num//den)
print(num % den)

num = num.astype(np.int64)
den = den.astype(np.int64)

quo = np.int32(0)

den = den << 31

for i in range(32):
   if (num >= den):
       num = num - den
       quo = quo | (np.int32(1) << (31 - i))
   den = den >> 1

rem = num

print(quo)
print(rem)