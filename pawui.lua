local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local LOGO_B64 = "iVBORw0KGgoAAAANSUhEUgAAAgAAAAIACAYAAAD0eNT6AAAACXBIWXMAAA7EAAAOxAGVKw4bAAAgAElEQVR4nO3dfXDcV53n+3erVC6Xr69KqLQajdarFcbr8Xg8Ho/HbYwxpjHGmOAJCeSJJCQQniaTyc2yubkslc1N5aYoLpuiqGwWMjyGxwRCgAwJIYRM+JEJ3qx/xpPJeILH6/H6Gq9RuTQurUrlq1Lpqu8f39N225FkqdXd5+H3eVWp5DgPPlF3/873fM/3fA+IiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiISAuVfA9ARCRm1SwfAjYAA0AP8Lvu131AL7DE/aNj7mscOA1MAv8d2A8cAE6VKuXpdo5dik0BgIjIArgJfyvwFmA7MMS5Sb5Rk8ARLBj4JfAicKRUKZ9Z5H9XZFYKAKTpqlneCfQD64BVwGuxlVEH0AV0X/CvTGMro2HgN+77MHASOAGc1spIfKlm+RJgM3AlsJvmTPjzcQj4AfAIcLhUKU+24c+UAlEAIE1RzfIu7CF5NbANWI1N+Is1CRwHMuAXwF7gGICCAmmVapZ3YCn8S4EPAuuBpZ6GMwm8AHwTeAoY0XtfmkEBgDTMrfRXAFcB12EPyVabxAKA54Gfue/aO5WmcO/pTcD7gMuwvfyQjACPA5/FsgJTnscjEVMAIAviVkbLgS3AB4BLsLS+L8PAk9jqaB8wqWBAFsK9p3uw9/KHsQDA12p/vkaBLwIPAsf1npdGKACQeatmeQ+WEv0Y7VntL8Qktmf6bWzf9KgeijIXN/F3A9cCt2L1Ks3Ytmqno1g24FG0NSALpABALsoVQW0E7sJWSaE7BTwGfAE4qIeiXMi9p3cCH8eyWe0o6mul/cCngWdKlfKY78FIHBQAyKzcCmkAuBn4MyxNGpNRbHvgAWC/AgFx7+l1wO3YHr/P7atmmwa+jAUCx/R+l4tRACAzqmb5cmyFdDfW5CRmp7HqaQUCBVVX1f9+4KPYUb5U7QU+Abyoo4MyFwUAch73oBwC7gSuJ/7UaL1TwMPA/ahwqjCqWb4Uq125A9vKim2fvxGnsM/wY6VKedT3YCRMCgDkrLojUPdhZ/lTNI0VC94PfAcYVyCQprpg9hPYUdWU0v3zoS0BmZMCAAHOrpIq2OS/zu9o2mICa67yKeB5nadOi5v8t2GFqxWg0+uA/NqLZT/26X0u9RQASG2//1Js8g+t8UmrDQNfxTICOkaVABfMXo9Neqs9DycUB7Gjji8oCJAaBQAFV83yXuxheS/W4KeIJrFWw/dihVN6QEaortDvdqzYr9frgMJTCwL2qjhQQAFAoVWzfAVwG/DvKEZh1MUcwzIBX0W1AVFxk/967NTKJaRVvNpMR7HP/LOlSnnC92DELwUABeUm/9uBf+t7LIE5g/Vavxfrta4gIHCuqc+lWNV77EdW2+EEcAvWNEhBQIEpACigapb3YY197kYr/5lMYwWCd6M906C5yf/PsGB20PNwYqIgQPTwLxrXz/8a7GiUXv+ZdQDbscZBV7hJRgLjXpePYHdTaPJfmBXA54Aden8XlzIABeKq/S/DPvhFOxPdqBNYIPD5UqU87nswYuom/9tJu6tfq72MdUbcp+2u4lEAUBDuaNQu7IKcfs/Dic0o8DWsZ4COCnqmyb/pnsF+lq/ovV0sSgEXgOvwtxWrcNfkv3Dd2ITzaWCFqzgXDzT5t8Qu9PMsJD3IEucmq43Y5D/kdzRRW4a1k70HBQFeuMn/Q2iyaoX3A9e6AmEpCD3E0rcKu/O8CO19W01BgCduC+tDWHe/Ib+jSdYdwHb3s5YC0AMsYS6avw54t++xJERBQJu5lf9NaOXfal3Y6aC1el8Xg17kRFWzfBmwA+vyJ811XhDgeSxJcxPRHuDDwErPwymCjcDN6FhlISgASFBdW9R7KG5//1arBQF3VrNchZUt4N7HG7Bjaurw1z43AbuqWa6jwolTAJCmlVi6VDehtVYtCLjDNViS5urH+tbv8D2QgunArlFep62AtOnFTYyL2neiff926QauBf7CNVqSJnA/y1uw9H+n5+EU0Qrgg2iLK2kKABLiovU12KpJr2379GMPy5tUQb14rm/FtVjLamVW/LkK2Kj3dLo0SaRlALgRCwKkvQax4qmr3AQmDXBB7C7gA6joz7flwK3odUiWAoBEuCh9M3CD77EU2BosE7BVe6cL535ma7Giv82ehyNmB1YQ2O17INJ8ekilYwiL1rUP7ddWbALTMaqF68X2/XeiZ1NIbgVWKahNj17QBLiCqe1AxfNQxArW9gC36BjV/Lltkxuw2yqXeR6OnG8lcAmqx0iOAoDIuah8JbZykjB0AVcA16seYN62An+KLqsK1Y3AkLIAadGLGb9urGhqve+ByHmGgPcBO/XQnJvroXA1sMX3WGRWK7Eso7JaCdGDKWJuYhnCqs8lPJuwIEBnqWfh3sOXYUHsEs/DkbkpC5AYvZBx6wHehY7phKoTK2i7XmepZ7UOuBy7tVLCth47FaAsQCIUAMRtAFs9Sbj6sCBth1ZO53MXVl2NpZYlDpejOo1k6IEUKVf5vxHt/cdgI3Yts7YCHBcM7caqy7WijMdWYI0yWmlQABCvPiwal/BpK+DVBoErUQAbmw7stEav74HI4ikAiJA7WjaEbkmLibYCHPf+vQp7/xb6ZxGpPcBA0d/HKdALGKce4J2o619sNmKr3qKvnrZh798+3wORhvRhTcfUHjhyCgDi1ItW/zHqxAreLi1qgyBX+PdO7IikxOvtKJCNngKAyFSzfAmW/tfeaZxWYnuoq30PxJOt7kvtfuO2FejTNkDc9OLFpxt4M3rtYrYVuKxoBYFu9f82YIPvscii1W4f1QmOiGkSiU8Ptocq8erFUqhFa327CZs0tPpPwxtRHUDUFABExO0bD6D90xRsBi4vyo2BLtvxVqwQUtKwDdUBRE0BQFy6sFWjeqbHbyn2WhYlm7MJ+38tRMBTEH3AOteUTCKkACAuXcAf+x6ENM064C1ubzxZbvX/NpS5SpG2ASKmACAuy1H1f0qWYVsBqU+MWv2nay2q6YiWAoBIuP3/PnRrWmo2AG9NtS+AVv/JW4cyANFSABCP2uU/es3SUqvrSPVonFb/aesCVqa+jZUqTSbx0P5/ujZidwQklQVw/z/bSDe4EfNHqC15lBQAxGMZlm6T9PRixVSpdQccxILWHt8DkZZahwKAKCkAiMcyrAWwpGkDUEksC7AZBa1FsBYFAFFSABAB1/+/D+2jpmwQa/E86HsgzeD2hMuoaLUIhoAu3QsQH71gcViKHqRFsAHYlsiDdIP7UtOq9HVgQUCh7rZIQQoPmiJYBrzO9yCk5VYBbyHy9qougNkErPE9FmmbIRQAREcBQByWkkhqWOZUmzgrkWcB+oE/we6tkGJ4HWoIFJ2YHzJFshQVABbFGuBNxF3voeK/4lmJMgDRUQAQhyXYqkrS14ntnUfZOc91/vsT0jvSKHMbQhmA6CgAiMMSdJa6SFZht6zF+PlcgwUwOhZWLCtQABCdGB8wheLOhS9H6bUi6ce6q0VVDOgClo3YuXAplg6gzx1ZlkgoAAhfJ5FNBNIUq4jv5sdu7Oz/kOdxiB+96NhnVBQAhK/WBEiKJcZtgNXYuGMaszRPD7ZgkUjogxq+JcDv+B6EtF2M2wCr0eq/yP4FygBERQFA+DpRAWBRRbMN4PZ+fx/1qyiyPhQAREUBQPg6UAFgUa0E1kayDTCEjVcTQHH1oi2AqMTwYBG9TkXVD/wBVlwXutVYACDF1YMCwKhoYgnfEuLaB5bm6cAm1qC76rkMhfb/RacAIqMAIA56nYprNbA+8G2AbuD3UKBadNoCiEzIDxUxqgEothi2AZT+F9AWQHQUAIRPpwCKrQNrrxvyNsAqVP0vRnNKRPRiha8DvU5FF+w2gGtV/XsoABDT5d4TEoHgHijyKp3EfTWsLF4/dsY+xAt2BrEMgLapBOx9oHklEnqhwqcaAOnAJtoQ99mHsJvgRCQyCgBE4hBqANCPqv/lHG1ZRkQvlEgcVgArA6wDUAAg9brRUcBohPYwEZGZ9QCvBZb5HkiN6///u+iUipyjGoCI6IUK37T7EhkgrG57/e5LzxGRCOmDG74p4LTvQUgQQqsD6EPpf5FoKQAI3zQWBIisIKwAYAALAkQkQgoAROLRC/zrapaHcixUBYAiEVMAIBKPDmzF7X3V7U4j/MsQxiIijVEAEAdtAUhNH2E03unCVv+hZCMkDFOoaDkaCgDCNwWM+x6EBKMXS737NkAY45CwnEYLlmgoAAjfNDDmexASjH5s8vVNJwBkJsoAREQBQPgmgVO+ByHB6AF+N4Ab15YT5uVEIjJPCgDCN4UyAHLOEsKovl9OQF0JJRhK/0dEAUD4poD/6XsQEpQ+/O+/d6EMgLzaSKlSnvQ9CJkfBQDhmwSGfQ9CgtKD/+N3y1AGQM6ntuWRUQAQvml0CkDO143/C3iWoyOAcr4xtAUQFQUA4ZsCRn0PQoLS7b68cE2A/leUAZDzjaAAICoKAALn9tP0wZJ6XfjNAGj/X2Yygm1ZSiQUAMShFgSIgE2+r/F4FHAZSv/Lqw2jACAqCgDiMAEc9z0ICYrPbQD1AJCZqAtgZBQAxEEBgFyoC38BgLYAZCanUQYgKgoA4jAJnPA9CAnKUvwV4S1FWwDyav+MMgBRUQAQhwngN74HIUFZgr9JWF0AZSYqAoyMAoA4aAtALuSzEY8CAJmJigAjowAgDrVugEqvSY3PDIDIhSbQceXoKACIQKlSrl0JrFsBpUaV+BKSo8CYe1ZJJBQAxGMC+5CJiITmGPaMkogoAIjHOHDI9yBERGZwBDjjexCyMAoA4jEO/L3vQYiIzOCfUAAQHQUA8TiDZQBUZCMiIZnGtie1BRAZBQCRKFXKU8BJ1BBIRMIyBpx0F5dJRBQAxOUM8IrvQYiI1DmK0v9RUgAQl3HgoO9BiIjUOYwCgCgpAIiLCgFFJDQKACKlACAutV4A474HIoWmZi9SMw38HXomRUkBQERcl60RtA0gfk2inu9iTgFHS5WyTgBESAFAfMaAF30PQgptAh35EnMAeyZJhBQAxGcU+CXqByD+TKFtADEvoQAgWgoAIuNSbYdRPwDxZwzt+YoFgX+L3gvRUgAQp1Fgr+9BSGFNowyA2P7/Ee3/x0sBQJxq2wAiPpxBx75E+//RUwAQp3G091Z0PvfhJ9ApAFEAED0FABGqOw54wPdYxJsJ/O29jnv8syUMk8Cv0PsgagoA4nUaeN73IMQbn2fxx9EWQNEdRvv/0VMAEK9R4G/cdymeM3hafblb38bRNkCRPYtlISViCgAi5a4HPoaaAhWV7258/xOlf4tqEi0+kqAAIG4jwE/RkawiGsdvAZZ6ARTXIeCw0v/xUwAQt1pb4GHfA5G2830UbwxVgBfVcyj9nwQFABFzpwFOYh9IKRbfGYDTnv988WMCpf+ToQAgfqeBn6GCrCKZBMY8p2BHUQBQRIdR+j8ZCgAiV6qUx7F+AEd9j0XaZhwrwvNpFK0Ci+gZlP5PhgKANIwAT/oehLRNCJPv6QDGIO01Bvw19tpLAhQApGEE+Al2OYekbxz/k+8o8FvUEKhIMiz9r+3GRCgASIDrCXAEeNr3WKQtRvG8CqsrQFXQWQyTwBPo9U6KAoA0nAJ+iAqziuAUYRz9PE4Y45DWOwzsdzVHkggFAIlwVbkHgRd8j0VaboQwVmLDKAAoisexjI8kRAFAWoaB76N92ZRNYJO/7xoAsAzACexqYknXCPBzVPyXHAUACXHpub3AS77HIi0zAvzW7cF7VaqUR4F/RMfCUvcMcNTVGklCFACkZxj4HmoMlKoRwkq7H0I9KFI2hor/kqUAID1jwPPYg1nScxJLvYfiEHYCxXtGQlrieaz4T9uKCVIAkBiXGj4GfB3bL5Z0TGOT/zHP46g3DPw3VHeSojHgEVT8lywFAAkqVcqnsX071QKkZRz4jXt9g+D2hQ8RVlAizfE8sE+r/3QpAEjXceAhdGd7Sk4Q5n57bRtA0qHVfwEoAEhUqVIew1p37vU8FGme44QZABzDxqXC03Ro9V8ACgDSdgKrBQjhzLgszhQ2yQa30nbHT3+NVoup0Oq/IBQAJMxF7y8Cz/oeiyzaMPB3Ie3/X+AA8IrvQUhTZGj1XwgKANJ3Evg2Oscbu4OEXdR5CAsCdBdF3E5hzwut/gtAAUDi3B0B+4EfoJatsZrEJthgezu41eIvURYgZlPYc2KvVv/FoACgGIaxPb3DvgciDTkJ/L0r7AzZASzYVP+JOB0CvklYnSalhRQAFIA7q30Q+ApK0cboEPCy70FcTKlSPgX8V8LqVCjzMw58CXhFPf+Lo9P3AKQ9SpXy6WqW/wh4I3AZCv5iUbvmOZbU+n6sVmEVeo/F5DngKXfBU+FVs3wp0AUsA5YAS933Tl79vp7GAqgz7vt4LFsoCgCK5TgW5W8AVnoei8zPMeBvY3mgYMcU/wtQAfr8DkXm6QT2XDjheyA+VLO8E+gBurFJvxsYAF6HvYe7gF7OBQQXBgBT2LbJMPYz/E01y09i1yefAk6Fun2nAKBASpXyZDXLD2AdAj8OLPc8JJnbFJb6P+B7IPNVqpSnqln+IpYF2OV7PHJRk8DD2IU/headqGZ5Fza592KT/R9hWauVwGosCFhMBmsSq7l6CcirWX4YCxCOA6MhXOcNCgAKp1Qpn6pm+Q+wrYDdvscjczqFVdYH1/znIg4C+4At2KpJwrUf+C4FOCZczfIeYAU28a/DJv0NwBosxd9MS9yfsQ64HssGHAB+BuyvZvkx4ESpUvbaPbPk8w8XP6pZvgyb/O/HPhASnmngKeDuUqUcTQagpprlO4C7ge2+xyKzOo5lAp903RyT4/byV7ivTcBb3fce/NWoHMVqLn6GBctHfAUCygAUUKlSPlPN8r3At4C/QFsBIRrF9tIP+h5Ig/YDL2ArLGUBwjMGfAPIUpz8q1neBwxh6fy3AjuwICCEwtSV7uta4Gnge9Us3w8ca/cJDGUACqya5WuATwF7UDAYmuew1f8LvgfSqGqWVziXBQjhwStmCngcuLNUKSfTG6Sa5R1Yen8VVoT6TmAjlo4P2Sj2enwf2yYYbleNgB76xXYU+CxWBLPZ81jknDFsDz34s/8X8SLw18B6LOUqYXgZ+Bx2wiR6buJfgU38bwUuxfb1Y5nfuoH3Y9uy38IyAi+3oyhTUXmBuX2nA1gtgJq3hOMQ8ItQjw7Nl3uAPYdtBwRR9SwMAw8AB3wXoDVDNcv7gZ3Ax4AvAP8HVngXy+Rfrx/434H7gMvc/1tLxfhDkiYqVcrj1Sx/FoueP4ZFo+LPGO4udt8DaZIDwM+xWgD1BfBrHDvy90zswWU1y7uxVf6fYnvpg6SzoN2OBTGfr2b594GDraoNSOUHJovgWrg+DDyJnV8VP6axCfPHAV/7uyAuC/AUFtToveXPJHYt+FeIuNd/NcuXVrN8PXa07n5sxTxEenNZD/AfgHuBbdUsb0kdQ7AZAHd8owerIK61YlzGufOancy/uGMK+wBMYq1Vx7GV1kiKFbANOoalBoeAbV5HUlzDwI+xvfOUHAT+ClvVrPE8liKaxt5Tn8GOnEW5HVPN8kFgK/BeLO2/zO+I2mIPVqN1bzXLn2l2R9CgTgG4tM4KLJ3TD/ye++tu99XLuRR1rVfzfExgE/4ZYIRzHZl+je23ngROFr0PtusPsAuLOtd5Hk7RTGKVwPeUKuVY+v7PmzuW9QngJnQssN0OAHdhR/5iaSl9llsMrgeuxlb+vaS34r+YY8A9wOPNnKe8BwBu0hnCJvr1WIe6bdiL3GrTWO/mfdgtZgew9o0nY42SF8u1yLwMuBM7QyvtcRj4JPCtVN97OhboxWFs4ngyxn3/apavwN4vH8VOKjW7Y19MRrFA7lvNCgK8BQBuolmDFQe9DXtxB32NB9smOA78CDu69ApwvIhXY7qWmdcDt+P3NSmKceBrwKdKlfJJz2NpGbeS+3Os2FQdKFvvBPBp4OHYakrcnvc6bNV/A1ZAqqCxyUFA2wOAapb3YhP/ZuBy9z2kRg3T2BbBU8BPsf3LoykcmVkIl7K9CbgV24OS1pjGOubdW6qUn/U9mFarZvkqrP3sNagDZSuNAJ8HHixVylEV/bmt4ApwM7b6L/KqfyZNCwLaFgC4VP8GrCXj5ViHppBNYxc4PAs8gd3q5K1nsw/VLB8AbgE+Qnu2ZIroONaM6Ysx7s82wm0F3IU93IMtRI7YCHaq5zOlSjmq/h6u0O9S4DasXa5W/TMbxbZpv7aY50bLAwDXpWkV9mH/AFbFGZtR4BmskrlQgUA1y4ewrYAbUPFWs41inb/ui+1BvRguvXs9lglQnUlz1Sb/z5Yq5WOexzJv1SzvBNZic8QNqHPkfJzGaiMeb3SruqUBgNtL3gJcCVxF/Mc2RrHLG36IdTc7lmrBVr1qlq/GKrgvRR/MZpnAskufKlXKe30Ppt3cFtPHgA+h7FKzxDr5L8e2gm/FTiHFPk+00yvAB4F9jcxFLUmvVLO8w00aH8GaNbyfNF7UbiyQeQBbvexyafLUHcEuDXqUAtwb3gbT2PHTb5Pemf95cc2nHsECavXiWLxYJ/8u7Kz7fcAlpDFPtNNa7JTHykb+5aZnAFx6bzPwYazQJ6QCv2aqnRp4FNsaeDn1PVy3HXAL9rqqirtxJ7HLWD6v3hP5diyYrqCHf6NOYM+hByKb/HuAdwN3YNvE2u9v3H/GeoiMLORfamoA4Cr8d2IFHFua+d8O2CS2HfAVICPxbQGX8bgJ26trKOosuDHsYX1fSlexNsrVCO3GgoAtpLtgaJUTwFeBL8R0hNRddHMN546EavJfnAmsVuuLC6kHaFoA4F7Qm7DJv4iXfpwGHsPSmi+lvLJzgd612DEdtXadv3Fs3/8zpUr5Bd+DCYUrALsCWwmuRycD5usI8HXgq5FN/kNYod8tFHOuaJXjwOWlSvnAfP+FpgQA7ujGB7GrGIt8ZnMSK8p4CDs1cCTVRkIufXcZFvCtQxH8xYxjV+Pej7VkTTZL1Ah3TPh6rBAsprvcfZgEXga+BPxgoWlfn+q2EW9CBcWt8Bjw4fkuQBcdALgX9Dbgzyj25F9vDOso+AjwYmxduObLNezYjR1F2YQau8xmAtseug9N/rNyBWHXYu+ntWg7YCbjWOOoz2HvpWgKKDX5t8Uklpn9xnwWn4sKAKpZvhLbw/lztAK80BRwFPgCdk7zqOfxtIQr+tyIvel2oq6BF5rAKv0/CzyVakaoWdyRsHdjE8UGFATUG8ZOTXwOKzqOpheJyxLfiib/djiCbQUcvNg/2HAA4Pb878JW/pr8Z3caO57zEPahTW4CcIVcg1gK92qUwq3R5N8Ad2fAFZwLApRZtIf6o1ixcVSFxm6uuBWbKzT5t8cXgVsvFiQ2FAC4/d/bgP+AJv/5OIPt/z4AvJDqcUG3JbALOwK6mWJ3DhwD9gIPosl/wVwQsAd7L22huO+lM9h+/0NEtt8PZyf/92PzRb/f0RTKKPDWixUELjgAcMU6H8JumVJkPn9T2Af5fuBp1wglOW5LYD22JbAL2xIoWpA4ghWBfgkL+DT5N8BllrZiR053YxNIUd5LtavKn8cm/xdjWzjUXSimyd+Pb2EFgROz/QMLCgDqjut8DqVyGjGNNYF5EHgs5XPg7h7va7CLn9ZRjBVc7aH9A+ChUqX8sufxJMHdIHgttr20ivTrAsaxW0i/j6X9T8SU8oezWeIbsKOdqgvy4wzwtrlajS80ANiEtS/VBR6LMwZ8BysQfCm2D/d8uWzRRuC92C2Qq0i3NmCSc+eyHy5Vyic8jycpdcdO34udOOn2O6KWmMbOcj8HfBPr7x7Vqh/OFnJei90fMkhxsjYhehS4cbYswLwDALeX8yD2IZTFO4M1hbkXOJBqEABnGwddArwHe3intiIYw7pBfhPbpx3zPJ4kue2lTcB12PbSEOkElGPYFuH3sOxgNI196rks8aXY3SFq7+vfGeAtpUp530x/c14BgCvI+XfYZKUXtHlqQcB92B5fsnvF7sGwErtM6U+xc96x9w2YBI5hr+F3sdcwmqNZsXKLkUs5F1DGvB15BsscvYD1DTkQ46q/pprlW7Hn2SbS36qJxVexWoBXLTLnGwDswB5wuraz+SawavF7KUDBmEsPbsH2c7dgQUFsl8BMY4V++7B92qdSLeoMlSsQ3IS9jyrYtmRMAeUk1ifkReDHwHOxNwxzN8B+CivYjO0znbIR4A2lSvnIhX/jogGAO9r1XSzlJq1ROy/+KeD5uao2U+G2BSrAO7A6gVXE8QA/g13l+zSWrn055e2b0LnagG1YVmkrti0Q8uRTu0V0H/ATEjkR5Cr+78QK/1Ksz4jd/1WqlO++8DfnDABclH0FlppS6r+1JoEDWBDwTBGCADgbCGwF3o5lBEJdyY1jK7b9wBPYik17/YFw2wIV7H20GcsshXRMuXZC5ADwU+BJ4GQKwWPd0fBPoON+oToKvP7CPhIXCwD6sbvuN7dwYHLOFPASth1QmCAAzmaatmEZgS1YRiCEo4NjwGHswf0zbJtm2O+QZDbumbUDeBv23BrCb0ZgEpv4DwI/xyb+Y6ls9bnanj3YwmU1WiiG7PJSpfx4/W/MGgC41f9HsMp/aZ/6IKBwHeRcILAVe4BvxB4qfbT3wTKNtXA+hKVqf4YdyYp6j7ZI6jICb8XeRyuxgLJd76MzWIHoy9jE/yxwPLXPczXLt2BFf5tR0V/oHi5VytfV/8ZcAcBy4G+wXtzSXlPYivNO7MavpB4a8+HSiuuw1dzrsVMDK2jdam4aW+0fx9JlL2MTf9RV2UXntpg2A2/C7qgYdF/dNPcIYe39cxJ7Dx0Bfol18htOIdV/Idfs6z4sAxDitp2c7xTwB/XbAHMFANuxyFUpHT9qpwPuwrF08R8AACAASURBVPH/95/BsgCbsFWVxGsSSKL4yTXzWQNciQUAqu6XRgxhJwWGgG9Ws/yZyAsEX3Zfq9CtlTF4BWu+1/Sj2U1Jf7oswAEsRaGtgLhNsMjmEiFwq/7LgHuAP8MK/TT5S6O6sHqRjxP5lkCpUj4D/JQEt/oSNII1/DnUisLsplXulyrlyWqWfwf4E+CmZv13pe2iDgDqKvyvwo6orkMnVKQ5agWC3cDvVrP8IeBgpKcEMuxugEH0+QhV7fK9x1v1Hmt2AdQoNuADTf7vSvucIdIAwO3Pbsa6+N2C9afQw02abRC4HusgWHH9JGIzDPychE/8RG4a+DLw5VKlPNaqP6SpAYBLUbwCfJJE9pELprb6b9kbrlXqUv53Y6v/FX5HJImrFZbeBVzh2khHwz2rn8KOBCbb8yNiT2KL6ZbOo00/AuXeWE8Dn0dvrNiMY3tNUaU03X7sR7CV/07UzU/aYymwDbgD+EiEdQGHgP0U8N6PwO3Huv0dbXVDtpacgXZFJl/CIkyJxxjwj74HMV/VLF9SzfJayv9mbH9WKX9ppw6szuRm4GPVLF/j6lCC53oC/AQVA4bkKFa4vL8d3Vhb+UY9iVUvHmnhnyHNNYpdGRo8d3Nb7Wz/tdi+rIgvK7C6gI8DG90R1Bi8ABxEp7dCMIrNmc+0KwvbsgDARS/7sKOBSjGFbwK7LjT4gM3tt16Brfx3oZS/hKEX6x54J7A9huJA18/gEdQYyLdJ4D8Bj5Yq5ba1aW5pqsr9jzwGfKOVf440xQjwN824YrKVqlk+ANyA9fHfiFL+EpYu4BKsOHC3u3sidM9i3QGjK/5NyNewS/Xa+hq0Y69qFLsx8Lk2/FnSuGHsbHCwqlk+BHwUO+K3FvXxlzAtwYoDPw5cFfoJgVKlfBr4Opb9U+F2+z2OVfwPt/sW1pY/QN3/0GHgXtQfIFRnsOObQab/q1neUc3yNVgf/5vQVaYSvk6sNfrHgGuqWd7neTwXsx8r2lZfgPZ6HDs2f9jHFextWUG5/7EXsIKtKIrMCmYE+EU7957myxVTbQBux4qsdL5fYtGBZapuBW6qZnmw71239fdN7I6A4J4DCZrGtsc/CRzwMflDG1OorqrxGex/+Gi7/ly5qGmsACjzPI5XcZ39tmCp1CuA0FdRIjNZjR0TfH/IQQCWAXyESDuBRmQaq4vzOvlDm/dQ3QrzKSwTcKKdf7bMagxL/x33PZB6bvLfilX678H6r4vEahD4MHCzq2UJjpuIfgS8iG0LSvNNYgV/9wEv+5z8wUMRlWsS9AMs+lEDCv9OAN8PqfufS/tvwlb+O4Hgj1OJzMMg8H7g1mqWB1nHUqqUTwEPoYLAVpgE/jM2+bfkdr+F8lJF7YKAh7EgQEdP/BnDajP2+R5IjZv8N2J7/hWsolokFQNYLcstoQYBwPNYJ1dlaZtnApv8H8BTwd9MvB2jcjccfQvrfKQgwI/jwHddQOZd3eT/cazBjyZ/SVEfAQcB7nnwKFakplMBizeG9fa/HzgeyuQPns9Ru/OnX8YiI1WetldQq3/XP71WMb0bpf0lbbUgIMjtALcV8AWsf0sQC4RIjWIp/78EToQ0+UMYjVRGgAexNojB7EMXwHHgkRBW/3WT/8ewgj9N/lIEfdg9FqEGAYexBjUH0AKtEUewi32+CIyENvlDAAGA+6GcxPZG/hN6o7XDKLbPt9/3QJxVwG3AZajaX4ol6CAAyxDejx3dDm4CC1iGnWD6aqlSPhXi5A8BBABwNgg4gb3RVBjYWlPY7V8PBbL6X4m19n03mvylmIINAtzpoKeBr6BTW/MxidW23Q38yNW6BSuIAADOCwL+Ekub6M3WGiewD7P3jozVLK+djb4G6PE8HBGfQg4CxrFJ7WvouTyXU8B/xAr+Xgixs+qFSr4HMBN31/u12FGwoD4MkRvFRaeuANMbd0HKtcAdqL2vSM0p7Ij0A6VKOaiOqa6B0fVYV8MBv6MJyjSW8v86li0Jcr9/JkEGAADuGs092D7KOs/DScEkVvV/W6lSPuhzINUsXw5cil2ZusbnWEQCdAorHHuwVCmf9D2YetUs78dlKrDGRsFkkT05gQVsTwD7Q79O/ULBvnhu7+RxLAB42vNwUnAcO9bzis9B1LX4vRXrkS4i5+sDbgCudxNuMEqV8jDWx/4+7JbXop7cmsbmpY9jtWt7Y5v8IeAMQE1dW9gPYh8KNYdZuBHgq8AnfRal1N3sdw/W6KfT11hEInAUm1weLlXKI74HU6+a5T3AJdgCbTXF+iy/AnwXCwBeimGvfzbBZgBqXBXqPizi/L+xyUzmbxx7o34pgIrUWsV/hWI9MEQasRLbb9/j6qKC4WqIHse28YrSJ+AU1rTuDvd9f8yTP0SQAahxzWJ6sbPit2GNY2RuZ4BngXtKlfIBnwNx16DeCnwIVfyLzNc0dmz3k8DTAQTx56lm+RJgO/A+rGYrxc/2GHaV/Q+xOqrgOvo1KpoAoMYVkFWAD2CFZFpJzmwS2AvcCbzo8w1bV/H/cVQ9LLJQ01jTrk8Cz4bQv6OeW5ytxrb1bsSKtlPYqh3DFlA/xn7+h2Jf8V8ougAAzu4lrwPeA9yEJpULTWJpubuB53xe9esCtj1uLKr4F2nMFPAi9jkKsuDMbVNsBN6LNfaKNRswgt2B8FMSnfhrogwA4GzU2YfdF/9hLA0l9qB4BSu0e9LnG9cFaluxxhhbiKDmRCRgk1gq+m6s+Cy4NLR7Lq/CnssfANYTRzZgGjvVsBf4a6xR2pFUJ/6aaAOAGnesbDMWdV5FvFFnM9Ta/H4am/zHfQ6mmuVrsC2Iq4jjISASutpVvZ9yl/UEyfVx2QS8A9saWEOYz4BhLLPyS+zZeQQ45jNr2k7RBwBwNuocArZhgcBOilcbMIFFr/djaX/fk38fVvB3O8UOykSabRRrFPRAqVI+4Xsws3HP5QGsPmAj8FYsE+j7RMMwtsLfD/wtbtIHxkPMqrRSEgFAjcsGrMcCgOsozkmBMeyo3wPAPt9pK7fvfwlWtLTK51hEEnUSu6r3G6VKOfj+/K4+YCX2fH4zsAMLDtqxUJvGJviXgF9hW6TH3dfpok369ZIKAOBs1NmNRZrvwopRer0OqrVOA9/Buvwd9P1mdvv+m7F9/21o31+kVY5itT6Ph3Y8cDbu2OAQlhV4PVbMvdb9XrO2CEaxyf0w9jP6J6xl7wn3+2O+n5OhSC4AqHET0SA2Gb0DW5GmFAjUotqvAI+WKuUjfodjqlm+CmsOchWw1PNwRFJXf9onqOOBc6nr69LvvgaA12IXg/W7731YUNDF+ZmCCawWYhSr2D9V9/1/YNmREfd1GrucJ+livkYlGwDUuEBgFdaCNpVAoNaY4hHsSNCw5/EA2vcX8WAKa05zJ7b9F2XxmntOd7uvLve1HJv4l3J+JnEKOxExgXU6rf8aAya0wp+f5AOAGpd6WokFAm/H9qAGvQ5q4Sax/auvYw0qDocS2VazfBmwGzuBoH1/kfaZxNry3oOdWdfkJ/NSmACgxgUCg9ixlDdgR1Q2EPapgWksnfUY8H3gQKlSHvU7pHNcOm8Ttu+/w/NwRIpoDLvw6zMhnwyQsBQuAKip24Nag1WmvhUrWgtpe2Aa29eqtaPch51RDSrCr2b5SuxWsOvRvr+IL8PYpWnfCO32QAlTYQOAeu7Y2kosdb0Oq05djxWi+DCFVa8+DfwcOAQcDSXdX89dC3oDtgcZUvAkUkSHsaJA743AJHwKAOq4rEAPNvGvwI6nvAELCoZo/TbBBFbV+xOsO9VhAr55ym2n7MBWHes8D0dELGu4D7t468UQFw0SDgUAs3DBQBdWL9CHBQS/jwUFa2hOQDCJrfRfwVb5/+D++kgMKbxqlq8F7sWuaNZ5f5EwTAFPYcdxvfcGkXCFXPjmlfvQjLqv2mq3BwsGagHBIPBv3Pch9/eXz/KfnMT26IaxhhSHgF9jZ1ZPua/TsRzjqWZ5P3A11nVRk79IODqxz+VJrDD3uN/hSKiUAWiQCwi6sEm/dn51mfu6sNf1FFbFX39WdQRrUBHFhF/PHfnbgx35G/I7GhGZxQjwGeCrMbQLlvZTANBkbuvgwkr46RDv726E+/9bj+377/Q8HBGZ21GsQFdFgfIqCgBkQapZPgDcCvxvWLZDRMK2F7iDiDsFSmto71bmzaX+twHXoslfJBabgJvRdp1cQAGAzItL/a8GPkx8LZRFimwJVrNzjbuvQwRQACDz1w+8F9jqeyAismDdwAeBHa7xmYgCALm4utT/NSj1LxKrIax+Z727fU8KTgGAzMcq4KMo9S8SO9UDyFkKAGRObs/wPcAW32MRkUWr1QNcpXoAUQAgs3LNjjZht/wp9S+Shlo9wDa3vScFpQBA5jIEfAClC0VSsxKrB1jtTvhIAemFlxm5a353A7vQ+0QkRVuwTMCA74GIH3qwy6u4CuG12MOhy/NwRKQ1lgJXAburWa7PeQEpAJCZDADXYUGAiKSrD7gF2KCjgcWjAEDO45qEVIB3o+uiRYpgHToaWEgKAOQsVwy0Cmv3qyNCIsXQCVwCXFHN8l7fg5H2UQAg9fqAK7GjfyJSHF1Y4L+lmuUXXmcuiVIAIAC4D/1m7My/HgAixbMSuA1YpaOBxaAXWWpWADeidr8iRbYVKwDWFmABKAAQ3BGgCrDD81BExK9lwA3AdnUJTJ8CAIFzHf+6PY9DRPwbQF0CC0EvbsG5C0EuAzb6HouIBGMT1gis3/dApHUUABRYXce/61Dhn4icU+sSuNP1BpEEKQAotn7gaqz6V0SkXh92KmCtugSmSQFAQbkCny1Y+l8fbhGZyXqsP4AuDEqQAoDiqh370x6fiMymE2sLvqea5SoSTowCgAJyH+Sd2NE/EZG59GB3BazTVkBaFAAUjDvWsxI79qfiHhGZjzXAR9FWQFIUABRPL/AebG9PRGQ+OoE9wC7XOEwSoACgQNzqfzV2vGeJ5+GISFy6gVuANdoKSIMCgGLpA96F7v0Wkcasw7YCVDycAAUABVHX9OcqdOxPRBrTiR0dVoOgBCgAKI4+4HLs+J+ISKN6sK0A3RUQOb14BVDN8iVY0d8V6DUXkcVbj+4KiJ4mg2LoB65EH1YRaY4l6K6A6CkASFw1y5diN/3t8T0WEUlKL9YgaKW2AuKkFy19A8B7sRoAEZFm2gi8DwsGJDIKABLmLvzZBOzyPRYRSdIS4Fpgq8s2SkQUAKRtAIvOdYmHiLTKAHYqYND3QGRhFAAkyq3+N6MLf0Sk9bYCV1SzvMf3QGT+FACkqx87968KXRFptWXAh4EN7tixREABQILcB3AtduWviEg7DGJbAboxMBIKANLUj934p71/EWmXDqzg+BLdGBgHBQCJcT3/VwG7fY9FRApnOXArujEwCgoA0tML/Ck69y8ifqzC2gTrGRQ4BQAJcd24VmK3dem1FREfOrF7R7a700gSKE0SaekB3o5u/BMRv2o3BupZFDAFAIlwq/9B7IIO7b2JiG+bUG+AoCkASEcX1vRnledxiIgALMV6A6xVQWCYFACkYwC4Dq3+RSQcg8AHUEFgkBQAJMDdx70FWOd7LCIidTqAdwMVFQSGRwFAGnqBd2A3c4mIhKQb6w0w6GqVJBB6MSJX1/hnh++xiIjMYiNWoKzupAFRABC/XuzonyptRSRUS1BBYHAUAMSvH9jjexAiIhcxANyICgKDoQAgYu7Cja3o6J+IhK8D6xC4uZrlS30PRhQAxK4XeCc6+icicegGbsYyl+KZAoBIVbN8CbAG2O57LCIiC7AN2K0rg/1TABCvHuzo33LfAxERWYBlWBZghY4F+qUffoTch2YAFf+JSJzWYvUAOhbokQKAOHVhqX/dtCUiMeoEPgis1rFAfxQAxKnW+U8fHBGJ1QrsnoBe3wMpKgUAkXHR8hDW+19EJFa1ewLWuqJmaTMFAPHpBt6MbQOIiMSsF2sOpCyABwoA4tML7PY9CBGRbhA/LAAAC35JREFUJrkM2KAsQPspAIiI6561Fl37KyLp6EJZAC8UAMSlB3groDaaIpKS3SgL0HYKAOLSC+zyPQgRkSbrAt6LsgBtpQAgEtUsX47dqT3keSgiIq2wB1ijLED7KACIRw/wdnT2X0TS1A1cjT3rpA0UAETAtf7tB3b4HouISAtdBgypO2B7KACIQxewFe2PiUjaerEsgO4IaAMFAHHoxqr/9XqJSMo6sEuCdFNgG+gHHLi69P9W32MREWmDAeBKlAVoOQUA4atV/+vDICJF0AFcC/QrC9Ba+uGGr9b7X6+ViBTFCuBSdOdJS2lSCV8PsM33IERE2qgTaw/c53sgKVMAELBqli8D1mM1ACIiRbIK2O6aoEkLKAAIWzfwJvQ6iUjxdALvQfVPLaOJJWzdQMX3IEREPNmO2gO3jAKAQLmrf9eg3v8iUlzLgMtRFqAlFACEqwtL/6slpogU2WXoSGBL6AcaLqX/RUSsCHo3OhLYdAoAAuT2u4aAtZ6HIiLiWwfqDNgSCgDCtAzr/qfCFxEROw692dVGSZMoAAhTF1D2PQgRkUAsAd6JsgBNpQAgTF3AZt+DEBEJyG6gR8WAzaMfZGDq9v/V/U9E5JxerDB6medxJEMBQHi6gNej438iIvU6gHehbYCmUQAQnuUo/S8iMpPtwGA1y7VAagIFAOHpBjb5HoSISICWAu/AFkqySAoAAuJu/1uDUlwiIrO5FD0jm0IBQFiWA29Ar4uIyGzWAKt0QdDiaaIJSxdK/4uIzGUJ8BZ0GmDRFAAEwp1t7QE2+B6LiEjgtqM6gEVTABCOZcA6FNWKiFzMJnRD4KLphxeOpcDv+x6EiEgElgLbUBZgURQAhKN2AkBERC7uzShjuigKAMKxDFjlexAiIpHYjhVOS4MUAATA7WN1owBARGS+uoE1Og7YOAUAYViKTf5qbykiMj8dwJ+gbYCGKQAIwzLgD3wPQkQkMuuxBZQ0QAFAGJYCK30PQkQkMgoAFkEBQBiWAWt9D0JEJDKDWD8AbZ82QAFAGGo1ACIiMn+dWAM1FQI2QAGAZ+4EQBdKY4mINOIP0fOzIQoA/OtE3axERBo1hDIADVEA4N8SoN/3IEREIrUCBQANUQDgXyd2C6CIiCzcIOqh0hAFAP51Aq/xPQgRkUj1AN26GXDh9APzrxPo9T0IEZFIdaBtgIYoAPBPWwAiIouzAm0DLJgCAP860BEWEZHFWI7mswXTD0xERGL3GjSfLZh+YCIiEjtlABqgH1gYpn0PQEQkYgoAGqAfmH+TwIjvQYiIRKwLFQEumAKAMCgDICIibaUAQEREpIAUAPg3CQz7HoSIiBSLAoAw/H++ByAiIsWiAMC/SeC470GIiEixKADw7wxw1PcgRESkWBQAeFaqlKeB06gOQERE2kgBQBjOAId9D0JERIpDAUAYJoBjvgchIhKpCdRPZcEUAIThDPBr34MQEYnUKAoAFkwBQBgmUCGgiEijNPk3QAFAGCaBI+hOABGRRvwWe47KAigACIA7CXAKeM73WEREIjSOsgALpgAgHKPAX/sehIhIhE4AU74HERsFAIEoVcrjwD60DSAislBH0RbAgikACMsI2gYQEVmIk8CY20qVBVAAEBZtA4iILMwxtPpviAKAgNRtA5zyPRYRkUjsx3qpyAIpAAjPMPCY70GIiETi5ygAaIgCgPCcAr6NXRAkIiKzOwW8UqqUJ3wPJEadvgcg5ytVytPVLD8KPAz8he/xSCGMYwWotVspR7B6lN9iD9jT7vu4++fHmLv16lKgC1jm/roL6Af6gN9xvx5w3weBHvQsksY8h70fpQH60IWplgW4DFjheSyShjNYsdRB7ObJX7vvJzm/icr0HL8GzjaumstYNcsvPM7awbmMY0fdVycWCKwF1gF/CGzAAoMl8/2fk8L6JsqWNqzkewAys2qW9wK3A//e91gkKhPYpP4KNtn/o/v1cWyin+LcxD4dwtGpapZfGBB0AN3AeuCNwFYsKOj2NUYJUgbcWKqUj/seSKyUAQjXaeD7wPUoCyCzO4NN8M9jxVAvcS49f3ayD2Gin40bW218teNc49UsHwaexZ5TtYDgTcA292sFBMX2TdQ4bVGUAQiYywLcCvyfvsciwZjALo56AfgF8CK2ZTSFTfTJtkOtZnktO9AJ9GKZgXcBO7D6AimO/cCVpUr5mO+BxEwBQOCqWb4KeADY7Xss4sUUlr6vn/CPu9+vTfrBru5byQUE9cHA5SgYKIqrgR+p+n9xFAAEzj3ktgCPoK2AohjHUvk/Bp7BVvyTFHzCn0tdMNCDbREoGEjXk8DNpUr5hO+BxE4BQASqWb4cuAL4AqqMTtVpYC826WdYxf40MKUJf2EuCAZ2AtdhQXSXz3FJU5wB3gm8kPJ2V7soAIhENcsHgE+g3gApGcVS+o9gk379Xr4m/SaoCwZWAZcAV2LHDZf6HJc07IvAXaVKWe3Sm0ABQESqWb4G+BKW4pQ4jWMFTN/D0vsnsFW+VjMtVHfUcCl2pPBKYA8whDqixuIU8HbgZQXIzaEAICLVLF8CbMeaBGlvMx6T2Jn87wE/wu4u10rfExcMdGJbAtuBG913HSsM1xTWF+VrpUpZnf+aRAFAZKpZvgxbuTyI7XFKmKaxffzHsX4OL2NH+DTpB6QuGFiFdd68DliNeqSE5i+Be0qV8rDvgaREAUCEXFHgJSgICNEprHnNd7Gje2No0g9e3RbBMs5lBXagz1cIngJu0Zn/5lMAECllAoIyxrlivmdxxXya9ONUlxVYybmswBqUFfDhIPBe7MY/fZ6aTAFAxBQEeDWBndX/LvA0bl9fD6l0KCvg3QhWrLm3VClPXuwfloVTABA5BQFtNYXdoPcD4IdYD35V8BdAXTCwGuvJcR1WN6ATBK1xBvgg1u3vjO/BpEoBQAJcTcAe4H50OqDZprDV/ePYpP8yVtWvff2Ccr0FlgO7gA9gbYjVZKh5TmGT/7Nq9dtaCgASUc3ypVh/gAew/Upp3BRWwf8U8FfAPlTBLxeoywqsw3rTX4X6CizWK8BHgX1K+7eeAoCEuJXJBuCzqFnQQk0DJ7FJ/7to0pcFcMFAN+dnBZZ7HVR8XgBuwQr+tK3WBgoAElTN8iHgLuAGVLk8l9qk/wx2Vn8v1qlPk740pC4rsBarXldWYH4eBT4OHNdnr30UACSqmuXd2BGme4BBz8MJyUyT/hiAHjzSTMoKzMsI8Bngy6VKecT3YIpGAUDC3JbAWuBu4N2eh+PTNNZz/1k06UubuUAArFbgOiwrMIiyAo9hC5RDSvn7oQCgAKpZ3oMFAHdgx5iKYBI4gu3p/5hze/qa9MUbFwx0YVmB92H9BYp2guAwtkX5VKlSHvc9mCJTAFAQ7sHTB3wEuBno9zuilqjdtPcEtto/hJrzSIDqsgKD2BHe67AC3pSvKR4Hvoyl/E/qc+mfAoCCcdsCg9hRm+uBAb8jWpTafn4G/MR9Hwat8iUedYWDG7HOd1eQ1hbBUeBh4CvACaX7w6EAoKDcQ6cX24/8ILb6CN00cBpb5f8CW+UfBCY14UsK3OdyGVYweDl26dcK4gsGprCA/EtYq+xxfUbDowBAap0ENwLvwvYm1/kd0VlT2Ar/ReBvsOK9Q8CEHiZSBK7V9zYsGNiDZexCDgaOAU9iE/8hNfMJmwIAOU81y5dgt6DtAsrAJvfXS1r8R5/BivZeAf7BfT8IHFXKUOTsZ3M9UAHegmUJun2OCdty2wv8DHgOOKZJPx4KAGROdVXL67Ejhf8KS0kOYoWEy93fn62SeQJ3PS529O4kdiRvBPit+/Uh7MGhvt8i8+Qydxuw7N0fY5/RNdgWQiucAo5jgfqvcIW2+tyKiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIzMf/DwoRM+udfvECAAAAAElFTkSuQmCC"

local B64_MAP = {}
do
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i = 1, #chars do
		B64_MAP[string.byte(chars, i)] = i - 1
	end
end

local function decodeBase64(b64)
	if type(crypt) == "table" then
		local fn = crypt.base64decode or (type(crypt.base64) == "table" and crypt.base64.decode)
		if type(fn) == "function" then
			local ok, res = pcall(fn, b64)
			if ok and type(res) == "string" and string.sub(res, 1, 4) == "\137PNG" then return res end
		end
	end
	if type(base64) == "table" and type(base64.decode) == "function" then
		local ok, res = pcall(base64.decode, b64)
		if ok and type(res) == "string" and string.sub(res, 1, 4) == "\137PNG" then return res end
	end
	local out = {}
	local n = #b64
	for i = 1, n, 4 do
		local c1, c2, c3, c4 = string.byte(b64, i, i + 3)
		local v1 = B64_MAP[c1] or 0
		local v2 = B64_MAP[c2] or 0
		local v3 = (c3 and c3 ~= 61) and (B64_MAP[c3] or 0) or nil
		local v4 = (c4 and c4 ~= 61) and (B64_MAP[c4] or 0) or nil
		local acc = bit32.lshift(v1, 18) + bit32.lshift(v2, 12) + bit32.lshift(v3 or 0, 6) + (v4 or 0)
		out[#out + 1] = string.char(bit32.band(bit32.rshift(acc, 16), 255))
		if v3 ~= nil then
			out[#out + 1] = string.char(bit32.band(bit32.rshift(acc, 8), 255))
		end
		if v4 ~= nil then
			out[#out + 1] = string.char(bit32.band(acc, 255))
		end
	end
	return table.concat(out)
end

local cachedLogoAsset = nil
local function findAssetFn()
	local env = type(getgenv) == "function" and getgenv() or nil
	return getcustomasset
		or getsynasset
		or (env and (env.getcustomasset or env.getsynasset))
		or (type(syn) == "table" and syn.getcustomasset)
end

local function loadLogoAsset()
	if cachedLogoAsset then
		return cachedLogoAsset
	end
	local assetFn = findAssetFn()
	if type(writefile) ~= "function" then
		warn("[PawHub] Logo skipped: writefile not supported by executor")
		return nil
	end
	if type(assetFn) ~= "function" then
		warn("[PawHub] Logo skipped: getcustomasset not supported by executor")
		return nil
	end
	local ok, raw = pcall(decodeBase64, LOGO_B64)
	if not ok or type(raw) ~= "string" or string.sub(raw, 1, 4) ~= "\137PNG" then
		warn("[PawHub] Logo skipped: base64 decode failed")
		return nil
	end
	local path = "PawHub_logo.png"
	local wrote, writeErr = pcall(writefile, path, raw)
	if not wrote then
		warn("[PawHub] Logo skipped: writefile failed -", tostring(writeErr))
		return nil
	end
	if type(isfile) == "function" and not isfile(path) then
		task.wait(0.05)
	end
	local got, uri = pcall(assetFn, path)
	if got and type(uri) == "string" and uri ~= "" then
		cachedLogoAsset = uri
		return uri
	end
	warn("[PawHub] Logo skipped: getcustomasset failed -", tostring(uri))
	return nil
end

local player = Players.LocalPlayer

local BLACK = Color3.fromRGB(0, 0, 0)
local EDGE = Color3.fromRGB(12, 12, 12)
local DARK = Color3.fromRGB(20, 20, 20)
local BASE = Color3.fromRGB(24, 24, 24)
local RAISED = Color3.fromRGB(30, 30, 30)
local LINE = Color3.fromRGB(56, 56, 56)
local WHITE = Color3.fromRGB(255, 255, 255)
local ACCENT = Color3.fromRGB(225, 58, 81)

local Library = {}
Library.__index = Library
local Page = {}
Page.__index = Page
local Multi = {}
Multi.__index = Multi
local Section = {}
Section.__index = Section

local function new(class, props)
	local object = Instance.new(class)
	local parent = props.Parent
	props.Parent = nil
	for key, value in pairs(props) do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local function frame(parent, props)
	props.Parent = parent
	props.BorderSizePixel = props.BorderSizePixel or 0
	return new("Frame", props)
end

local function bordered(parent, fill, border, props)
	props = props or {}
	props.BackgroundColor3 = fill
	props.BorderColor3 = border
	props.BorderSizePixel = 1
	props.BorderMode = "Inset"
	props.Size = props.Size or UDim2.new(1, 0, 1, 0)
	return frame(parent, props)
end

local function gradient(parent)
	new("UIGradient", {
		Color = ColorSequence.new(Color3.fromRGB(199, 191, 204), WHITE),
		Rotation = 90,
		Parent = parent,
	})
end

local function panel(parent, props)
	local outer = bordered(parent, BASE, EDGE, props)
	local inner = bordered(outer, BASE, LINE, { ZIndex = outer.ZIndex })
	local fill = frame(inner, { BackgroundColor3 = RAISED, Size = UDim2.new(1, 0, 1, 0), ZIndex = outer.ZIndex })
	gradient(fill)
	return outer, fill
end

local function list(parent, padding, direction)
	new("UIListLayout", {
		Padding = UDim.new(0, padding),
		FillDirection = direction or "Vertical",
		SortOrder = "LayoutOrder",
		Parent = parent,
	})
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

function Library:connect(signal, fn)
	local connection = signal:Connect(fn)
	table.insert(self.connections, connection)
	return connection
end

function Library:paint(fn)
	table.insert(self.painters, fn)
	fn(self.accent)
end

function Library:label(parent, text, props)
	props = props or {}
	props.Parent = parent
	props.Text = text
	props.BackgroundTransparency = 1
	props.Font = self.font
	props.TextSize = self.textsize
	props.TextColor3 = props.TextColor3 or WHITE
	props.TextStrokeTransparency = 0
	props.TextXAlignment = props.TextXAlignment or "Left"
	props.Size = props.Size or UDim2.new(1, 0, 1, 0)
	local class = props.ClassName or "TextLabel"
	props.ClassName = nil
	local label = new(class, props)
	table.insert(self.texts, label)
	return label
end

local function hitbox(parent, zindex)
	return new("TextButton", {
		Parent = parent,
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = zindex or 3,
	})
end

function Library:drag(target, onStart, onMove)
	local active = false
	self:connect(target.InputBegan, function(input)
		if isPress(input) then
			active = true
			onStart(input)
		end
	end)
	self:connect(UserInputService.InputChanged, function(input)
		if active and isMove(input) then
			onMove(input)
		end
	end)
	self:connect(UserInputService.InputEnded, function(input)
		if isPress(input) then
			active = false
		end
	end)
end

function Library:closepopups(except)
	for _, popup in ipairs(self.popups) do
		if popup.holder ~= except then
			popup.close()
		end
	end
end

function Library.new(a, b)
	local props = (a == Library and b) or a or {}
	local self = setmetatable({
		name = props.name or "Paw.hub",
		accent = props.accent or props.color or ACCENT,
		font = props.font or "RobotoMono",
		textsize = props.textsize or 12,
		key = props.key or Enum.KeyCode.RightShift,
		storage = props.storage,
		open = true,
		logo = props.logo ~= false and loadLogoAsset() or nil,
		connections = {}, painters = {}, texts = {}, pages = {}, popups = {}, flags = {},
	}, Library)

	self.screen = new("ScreenGui", {
		Name = "Paw.hub",
		DisplayOrder = 100,
		ResetOnSpawn = false,
		ZIndexBehavior = "Global",
		Parent = player:WaitForChild("PlayerGui"),
	})

	local outline = bordered(self.screen, self.accent, EDGE, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 500, 0, 606),
	})
	self.outline = outline
	self:paint(function(c) outline.BackgroundColor3 = c end)

	local black = bordered(outline, BLACK, EDGE, { Position = UDim2.new(0, 2, 0, 2), Size = UDim2.new(1, -4, 1, -4) })
	local back = bordered(black, DARK, LINE)
	local titlebar = frame(back, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20) })
	if self.logo then
		new("ImageLabel", {
			Parent = titlebar,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 4, 0, 2),
			Size = UDim2.new(0, 16, 0, 16),
			ScaleType = Enum.ScaleType.Fit,
			Image = self.logo,
			ImageColor3 = WHITE,
			ImageTransparency = 0,
			ZIndex = 5,
		})
	end
	self:label(titlebar, self.name, { Position = UDim2.new(0, self.logo and 24 or 6, 0, 0) })

	local main = bordered(back, DARK, LINE, { Position = UDim2.new(0, 5, 0, 20), Size = UDim2.new(1, -10, 1, -25) })
	self.tabbar = frame(main, {
		BackgroundTransparency = 1, ZIndex = 2,
		Position = UDim2.new(0, 3, 0, 3), Size = UDim2.new(1, -6, 0, 21),
	})
	list(self.tabbar, 2, "Horizontal")
	self.body = bordered(main, DARK, LINE, { Position = UDim2.new(0, 3, 0, 23), Size = UDim2.new(1, -6, 1, -26) })

	local from, start
	self:drag(titlebar, function(input)
		from, start = input.Position, outline.Position
	end, function(input)
		local d = input.Position - from
		outline.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
	end)

	local open, busy, saved = true, false, outline.Position
	self:connect(UserInputService.InputBegan, function(input, processed)
		if processed or busy or input.KeyCode ~= self.key then return end
		busy = true
		if open then
			saved = outline.Position
			self:closepopups()
		else
			outline.Visible = true
		end
		open = not open
		self.open = open
		local goal = open and saved or UDim2.new(saved.X.Scale, saved.X.Offset, 1.6, 0)
		TweenService:Create(outline, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { Position = goal }):Play()
		task.delay(0.4, function()
			outline.Visible = open
			busy = false
		end)
	end)

	if props.watermark ~= false then
		self.mark = self:watermark({ text = type(props.watermark) == "string" and props.watermark or self.name })
	end

	return self
end

function Library:destroy()
	for _, connection in ipairs(self.connections) do
		connection:Disconnect()
	end
	self.screen:Destroy()
end

function Library:settheme(a, b)
	local color = b or a
	self.accent = color
	for _, fn in ipairs(self.painters) do
		fn(color)
	end
end

function Library:setkey(key) self.key = key end

function Library:setfont(font)
	self.font = font
	for _, label in ipairs(self.texts) do label.Font = font end
end

function Library:settextsize(size)
	self.textsize = size
	for _, label in ipairs(self.texts) do label.TextSize = size end
end

local SIDES = {
	topleft = { Vector2.new(0, 0), UDim2.new(0, 10, 0, 10) },
	topright = { Vector2.new(1, 0), UDim2.new(1, -10, 0, 10) },
	bottomleft = { Vector2.new(0, 1), UDim2.new(0, 10, 1, -10) },
	bottomright = { Vector2.new(1, 1), UDim2.new(1, -10, 1, -10) },
}

function Library:watermark(props)
	props = props or {}
	local mark = { text = props.text or self.name, live = true }

	local outline = bordered(self.screen, self.accent, EDGE, {
		AnchorPoint = SIDES.topright[1], Position = SIDES.topright[2],
		Size = UDim2.new(0, 200, 0, 26), ZIndex = 50,
	})
	self:paint(function(c) outline.BackgroundColor3 = c end)
	local black = bordered(outline, BLACK, EDGE, { Position = UDim2.new(0, 2, 0, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 51 })
	local inner = bordered(black, DARK, LINE, { ZIndex = 52 })
	if self.logo then
		new("ImageLabel", {
			Parent = inner,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 5, 0, 3),
			Size = UDim2.new(0, 18, 0, 18),
			ScaleType = Enum.ScaleType.Fit,
			Image = self.logo,
			ImageColor3 = WHITE,
			ImageTransparency = 0,
			ZIndex = 53,
		})
	end
	local label = self:label(inner, mark.text, { Position = UDim2.new(0, self.logo and 27 or 8, 0, 0), ZIndex = 53 })

	self:connect(label:GetPropertyChangedSignal("TextBounds"), function()
		outline.Size = UDim2.new(0, label.TextBounds.X + (self.logo and 38 or 20), 0, 26)
	end)

	local wmFrom, wmStart, wmDragging
	self:drag(hitbox(inner, 54), function(input)
		if not self.open then
			wmDragging = false
			return
		end
		wmDragging = true
		wmFrom, wmStart = input.Position, outline.Position
	end, function(input)
		if not wmDragging or not self.open then return end
		local d = input.Position - wmFrom
		outline.Position = UDim2.new(wmStart.X.Scale, wmStart.X.Offset + d.X, wmStart.Y.Scale, wmStart.Y.Offset + d.Y)
	end)

	function mark:set(text)
		self.live = false
		label.Text = text
	end

	function mark:update(content)
		local keys, parts = {}, {}
		for key in pairs(content) do table.insert(keys, key) end
		table.sort(keys)
		for _, key in ipairs(keys) do table.insert(parts, key .. ": " .. tostring(content[key])) end
		self:set(table.concat(parts, "  "))
	end

	function mark:updateside(side)
		local data = SIDES[(string.gsub(string.lower(side), "%s", ""))]
		if data then
			outline.AnchorPoint, outline.Position = data[1], data[2]
		end
	end

	function mark:toggle(state)
		outline.Visible = state
	end

	local frames, elapsed = 0, 0
	self:connect(RunService.RenderStepped, function(dt)
		frames += 1
		elapsed += dt
		if elapsed < 0.5 or not mark.live then return end
		local ok, ping = pcall(function()
			return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		label.Text = string.format("%s | %d fps | %d ms | %s",
			mark.text, math.floor(frames / elapsed + 0.5), ok and math.floor(ping) or 0, os.date("%H:%M:%S"))
		frames, elapsed = 0, 0
	end)

	return mark
end

function Library:notify(props)
	if not self.toasts then
		self.toasts = frame(self.screen, {
			BackgroundTransparency = 1, Position = UDim2.new(0, 20, 0.45, 0), Size = UDim2.new(0, 280, 0.5, 0),
		})
		list(self.toasts, 8)
	end
	self.order = (self.order or 0) + 1
	local description = props.description or props.Description or ""
	local lines = math.max(1, math.ceil(#description / 36))
	local slot = frame(self.toasts, {
		BackgroundTransparency = 1, LayoutOrder = self.order,
		Size = UDim2.new(1, 0, 0, 30 + lines * (self.textsize + 3)),
	})
	local card = bordered(slot, DARK, LINE, { Position = UDim2.new(-1.2, 0, 0, 0), ZIndex = 60 })
	local strip = frame(card, { Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = self.accent, ZIndex = 61 })
	self:paint(function(c) strip.BackgroundColor3 = c end)
	self:label(card, props.title or props.Title or self.name, {
		Position = UDim2.new(0, 10, 0, 3), Size = UDim2.new(1, -14, 0, 20), ZIndex = 61,
	})
	self:label(card, description, {
		Position = UDim2.new(0, 10, 0, 24), Size = UDim2.new(1, -14, 1, -28), ZIndex = 61,
		TextWrapped = true, TextYAlignment = "Top",
	})
	TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Sine), { Position = UDim2.new(0, 0, 0, 0) }):Play()
	task.delay(props.duration or props.Duration or 5, function()
		TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Sine), { Position = UDim2.new(-1.2, 0, 0, 0) }):Play()
		task.wait(0.35)
		slot:Destroy()
	end)
end

function Library:loader(props)
	local outline = bordered(self.screen, self.accent, EDGE, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 300, 0, 92), ZIndex = 80,
	})
	local back = bordered(outline, DARK, LINE, { Position = UDim2.new(0, 2, 0, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 81 })
	local function line(text, y, color)
		self:label(back, text, {
			Position = UDim2.new(0, 0, 0, y), Size = UDim2.new(1, 0, 0, 20),
			TextXAlignment = "Center", TextColor3 = color, ZIndex = 82,
		})
	end
	line(props.name or "Loader", 0, self.accent)
	line("Script: " .. (props.scriptname or "Universal"), 18)

	self.outline.Visible = false
	for index, item in ipairs({ { "login", props.login }, { "close", props.close } }) do
		local box = panel(back, {
			Position = UDim2.new(0.25, 0, 0, 20 + index * 22), Size = UDim2.new(0.5, 0, 0, 20), ZIndex = 82,
		})
		self:label(box, item[1], { TextXAlignment = "Center", ZIndex = 83 })
		self:connect(hitbox(box, 84).MouseButton1Click, function()
			outline:Destroy()
			self.outline.Visible = item[1] == "login"
			if item[2] then item[2]() end
		end)
	end
end

local function tabButton(window, bar, name, width)
	local holder = bordered(bar, DARK, EDGE, { Size = UDim2.new(0, width, 1, 0), ZIndex = 2 })
	holder.LayoutOrder = #bar:GetChildren()
	local face = bordered(holder, BASE, LINE, { ZIndex = 2 })
	window:label(face, name, { TextXAlignment = "Center", ZIndex = 3 })
	return face, hitbox(holder, 4)
end

local function addTab(window, group, bar, name, width, content)
	local face, click = tabButton(window, bar, name, width)
	local tab = { face = face, content = content }
	table.insert(group, tab)
	function tab.select()
		window:closepopups()
		for _, other in ipairs(group) do
			other.content.Visible = other == tab
			other.face.BackgroundColor3 = other == tab and DARK or BASE
		end
	end
	window:connect(click.MouseButton1Click, tab.select)
	content.Visible = false
	if #group == 1 then tab.select() end
	return tab
end

function Library:page(props)
	local holder = frame(self.body, {
		BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 10), Size = UDim2.new(1, -20, 1, -20),
	})
	local page = setmetatable({ window = self }, Page)
	for side, x in pairs({ left = 0, right = 1 }) do
		page[side] = new("ScrollingFrame", {
			Parent = holder, BackgroundTransparency = 1, BorderSizePixel = 0,
			AnchorPoint = Vector2.new(x, 0), Position = UDim2.new(x, 0, 0, 0), Size = UDim2.new(0.5, -5, 1, 0),
			CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = "Y", ScrollBarThickness = 0,
		})
		list(page[side], 10)
	end
	page.tab = addTab(self, self.pages, self.tabbar, props.name or "page", 75, holder)
	return page
end

function Page:openpage()
	self.tab.select()
end

local function sectionShell(page, props)
	local window = page.window
	local column = page[string.lower(props.side or "left")]
	local holder = bordered(column, BASE, LINE, { Size = UDim2.new(1, 0, 0, props.size or 200) })
	holder.LayoutOrder = #column:GetChildren()
	local outline = bordered(holder, BASE, EDGE)
	local strip = frame(outline, { Position = UDim2.new(0, 1, 0, 0), Size = UDim2.new(1, -2, 0, 1) })
	window:paint(function(c) strip.BackgroundColor3 = c end)
	window:label(outline, props.name or "section", { Position = UDim2.new(0, 6, 0, 1), Size = UDim2.new(1, -6, 0, 20) })
	return outline
end

local function makeContent(window, parent, top)
	local content = new("ScrollingFrame", {
		Parent = parent, BackgroundTransparency = 1, BorderSizePixel = 0,
		Position = UDim2.new(0, 6, 0, top), Size = UDim2.new(1, -12, 1, -top - 5),
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = "Y", ScrollBarThickness = 0,
	})
	list(content, 5)
	return setmetatable({ window = window, content = content, count = 0 }, Section)
end

function Page:section(props)
	return makeContent(self.window, sectionShell(self, props), 22)
end

function Page:multisection(props)
	local outline = sectionShell(self, props)
	local bar = frame(outline, { BackgroundTransparency = 1, Position = UDim2.new(0, 5, 0, 22), Size = UDim2.new(1, -10, 0, 20) })
	list(bar, 2, "Horizontal")
	return setmetatable({ window = self.window, outline = outline, bar = bar, tabs = {} }, Multi)
end

function Multi:section(props)
	local section = makeContent(self.window, self.outline, 47)
	addTab(self.window, self.tabs, self.bar, props.name or "tab", 60, section.content)
	return section
end

function Section:row(height)
	self.count += 1
	return frame(self.content, { BackgroundTransparency = 1, Size = UDim2.new(1, -2, 0, height), LayoutOrder = self.count })
end

function Section:element(props, value, render)
	local element = { value = value }
	function element:set(new_value, silent)
		self.value = new_value
		render(new_value)
		if not silent and props.callback then
			task.spawn(props.callback, new_value)
		end
	end
	function element:get()
		return self.value
	end
	render(value)
	if props.pointer then
		self.window.flags[props.pointer] = element
	end
	return element
end

function Section:toggle(props)
	local window = self.window
	local row = self:row(15)
	local box, fill = panel(row, { Size = UDim2.new(0, 15, 0, 15) })
	window:label(row, props.name or "toggle", { Position = UDim2.new(0, 22, 0, 0), Size = UDim2.new(1, -22, 1, 0) })
	local on = props.def == true
	local function draw()
		fill.BackgroundColor3 = on and window.accent or DARK
	end
	local element = self:element(props, on, function(v)
		on = v == true
		draw()
	end)
	window:paint(draw)
	window:connect(hitbox(row).MouseButton1Click, function()
		element:set(not element.value)
	end)
	return element
end

function Section:button(props)
	local window = self.window
	local row = self:row(20)
	local box = panel(row)
	window:label(row, props.name or "button", { TextXAlignment = "Center", ZIndex = 2 })
	window:connect(hitbox(row).MouseButton1Click, function()
		box.BorderColor3 = window.accent
		task.delay(0.1, function() box.BorderColor3 = EDGE end)
		if props.callback then task.spawn(props.callback) end
	end)
end

function Section:slider(props)
	local window = self.window
	local min, max = props.min or 0, props.max or 100
	local suffix = props.measurement or ""
	local row = self:row(28)
	window:label(row, props.name or "slider", { Size = UDim2.new(1, 0, 0, 14) })
	local box = panel(row, { Position = UDim2.new(0, 0, 0, 15), Size = UDim2.new(1, 0, 0, 13) })
	local bar = frame(box, { ZIndex = 2, Size = UDim2.new(0, 0, 1, 0) })
	gradient(bar)
	window:paint(function(c) bar.BackgroundColor3 = c end)
	local text = window:label(box, "", { TextXAlignment = "Center", ZIndex = 3 })

	local function clean(v)
		v = math.clamp(tonumber(v) or min, min, max)
		if props.rounding == false then
			return math.floor(v * 100 + 0.5) / 100
		end
		return math.floor(v + 0.5)
	end
	local element = self:element(props, clean(props.def or min), function(v)
		bar.Size = UDim2.new(max > min and (v - min) / (max - min) or 0, 0, 1, 0)
		text.Text = v .. suffix .. "/" .. max .. suffix
	end)
	local set = element.set
	function element:set(v, silent)
		set(self, clean(v), silent)
	end

	local function move(input)
		local alpha = math.clamp((input.Position.X - box.AbsolutePosition.X) / math.max(box.AbsoluteSize.X, 1), 0, 1)
		element:set(min + (max - min) * alpha)
	end
	window:drag(hitbox(row), move, move)
	return element
end

local function chooser(section, props, mode)
	local window = section.window
	local options = props.options or {}
	local row = section:row(35)
	window:label(row, props.name or mode, { Size = UDim2.new(1, 0, 0, 14) })
	local box = panel(row, { Position = UDim2.new(0, 0, 0, 15), Size = UDim2.new(1, 0, 0, 20) })
	local shown = window:label(box, "", { Position = UDim2.new(0, 5, 0, 0), Size = UDim2.new(1, -22, 1, 0), ZIndex = 2, ClipsDescendants = true })
	local sign = window:label(box, "+", { Position = UDim2.new(0, -6, 0, 0), TextXAlignment = "Right", ZIndex = 2 })

	local visible = math.clamp(#options, 1, props.max or 4)
	local menu = new("ScrollingFrame", {
		Parent = row, Visible = false, ZIndex = 20, BackgroundColor3 = DARK, BorderColor3 = LINE,
		Position = UDim2.new(0, 0, 0, 37), Size = UDim2.new(1, 0, 0, visible * 18),
		CanvasSize = UDim2.new(0, 0, 0, #options * 18), ScrollBarThickness = 4,
	})
	list(menu, 0)

	local start = props.def
	if mode == "multibox" then
		start = table.clone(props.def or {})
	end

	local titles = {}
	local function selected(option)
		if mode == "multibox" then
			return table.find(element_value or {}, option) ~= nil
		end
		return mode == "dropdown" and element_value == option
	end
	local function draw()
		for option, title in pairs(titles) do
			title.TextColor3 = selected(option) and window.accent or WHITE
		end
	end
	local current
	selected = function(option)
		if mode == "multibox" then
			return table.find(current, option) ~= nil
		end
		return mode == "dropdown" and current == option
	end

	local element = section:element(props, start or (options[1] or ""), function(v)
		current = v
		if mode == "multibox" then
			shown.Text = table.concat(v, ", ")
		else
			shown.Text = mode == "buttonbox" and "select..." or tostring(v)
		end
		draw()
	end)

	local function close()
		menu.Visible = false
		sign.Text = "+"
	end
	table.insert(window.popups, { holder = menu, close = close })

	for index, option in ipairs(options) do
		local item = new("TextButton", {
			Parent = menu, Text = "", BackgroundTransparency = 1, LayoutOrder = index,
			Size = UDim2.new(1, 0, 0, 18), ZIndex = 21,
		})
		titles[option] = window:label(item, option, { Position = UDim2.new(0, 5, 0, 0), ZIndex = 21 })
		window:connect(item.MouseButton1Click, function()
			if mode == "multibox" then
				local picked = table.clone(element.value)
				local at = table.find(picked, option)
				if at then table.remove(picked, at) else table.insert(picked, option) end
				element:set(picked)
			else
				element:set(option)
				close()
			end
		end)
	end
	window:paint(draw)

	window:connect(hitbox(box, 4).MouseButton1Click, function()
		window:closepopups(menu)
		menu.Visible = not menu.Visible
		sign.Text = menu.Visible and "-" or "+"
	end)
	return element
end

function Section:dropdown(props) return chooser(self, props, "dropdown") end
function Section:multibox(props) return chooser(self, props, "multibox") end
function Section:buttonbox(props) return chooser(self, props, "buttonbox") end

local function input_box(window, parent, props, placeholder, zindex)
	local box = panel(parent, props)
	box.ZIndex = zindex
	for _, child in ipairs(box:GetDescendants()) do
		if child:IsA("GuiObject") then child.ZIndex = zindex end
	end
	local input = window:label(box, "", {
		ClassName = "TextBox", Position = UDim2.new(0, 5, 0, 0), Size = UDim2.new(1, -10, 1, 0),
		PlaceholderText = placeholder, ClearTextOnFocus = false, ZIndex = zindex + 1,
	})
	window:connect(input.Focused, function() box.BorderColor3 = window.accent end)
	window:connect(input.FocusLost, function() box.BorderColor3 = EDGE end)
	return input
end

function Section:textbox(props)
	local window = self.window
	local row = self:row(35)
	window:label(row, props.name or "textbox", { Size = UDim2.new(1, 0, 0, 14) })
	local input = input_box(window, row, { Position = UDim2.new(0, 0, 0, 15), Size = UDim2.new(1, 0, 0, 20) }, props.placeholder or "", 1)
	local element = self:element(props, props.def or "", function(v) input.Text = tostring(v) end)
	window:connect(input.FocusLost, function() element:set(input.Text) end)
	return element
end

function Section:keybind(props)
	local window = self.window
	local row = self:row(17)
	window:label(row, props.name or "keybind")
	local box = panel(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 60, 1, 0) })
	local text = window:label(box, "", { TextXAlignment = "Center", ZIndex = 2 })
	local waiting = false

	local def = props.def and props.def.Name or "None"
	local element = self:element(props, def, function(v) text.Text = v end)

	local click = hitbox(row)
	window:connect(click.MouseButton1Click, function()
		waiting = true
		text.Text = "..."
		box.BorderColor3 = window.accent
	end)
	window:connect(click.MouseButton2Click, function()
		waiting = false
		box.BorderColor3 = EDGE
		element:set("None")
	end)
	window:connect(UserInputService.InputBegan, function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if waiting then
			waiting = false
			box.BorderColor3 = EDGE
			element:set(input.KeyCode.Name)
		elseif not processed and input.KeyCode.Name == element.value and props.onpress then
			task.spawn(props.onpress)
		end
	end)
	return element
end

function Section:colorpicker(props)
	local window = self.window
	local row = self:row(15)
	window:label(row, props.name or "color")
	local swatch, fill = panel(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 30, 1, 0) })

	local popup = bordered(row, BASE, LINE, { Position = UDim2.new(0, 0, 1, 5), Size = UDim2.new(1, 0, 0, 158), ZIndex = 30 })
	popup.Visible = false
	local square = frame(popup, { Position = UDim2.new(0, 5, 0, 5), Size = UDim2.new(1, -28, 0, 120), ZIndex = 31 })
	local white = frame(square, { BackgroundColor3 = WHITE, Size = UDim2.new(1, 0, 1, 0), ZIndex = 32 })
	new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
	local shade = frame(square, { BackgroundColor3 = BLACK, Size = UDim2.new(1, 0, 1, 0), ZIndex = 33 })
	new("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 90, Parent = shade })
	local cursor = bordered(square, WHITE, BLACK, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 6, 0, 6), ZIndex = 34 })

	local hue = frame(popup, { BackgroundColor3 = WHITE, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -5, 0, 5), Size = UDim2.new(0, 12, 0, 120), ZIndex = 31 })
	local keys = {}
	for i = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i % 6) / 6, 1, 1)))
	end
	new("UIGradient", { Color = ColorSequence.new(keys), Rotation = 90, Parent = hue })
	local marker = bordered(hue, WHITE, BLACK, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 4, 0, 4), ZIndex = 32 })

	local hex = input_box(window, popup, { Position = UDim2.new(0, 5, 0, 131), Size = UDim2.new(1, -10, 0, 20) }, "#RRGGBB", 31)

	local h, s, v = 0, 0, 1
	local function draw()
		local color = Color3.fromHSV(h, s, v)
		fill.BackgroundColor3 = color
		square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		cursor.Position = UDim2.new(s, 0, 1 - v, 0)
		marker.Position = UDim2.new(0.5, 0, h, 0)
		hex.Text = string.format("#%02X%02X%02X",
			math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
	end

	local start = props.def or WHITE
	h, s, v = start:ToHSV()
	local internal = false
	local element = self:element(props, start, function(color)
		if not internal then h, s, v = color:ToHSV() end
		draw()
	end)
	local function push()
		internal = true
		element:set(Color3.fromHSV(h, s, v))
		internal = false
	end

	local function ratio(position, origin, size)
		return math.clamp((position - origin) / math.max(size, 1), 0, 1)
	end
	local function pickSquare(input)
		s = ratio(input.Position.X, square.AbsolutePosition.X, square.AbsoluteSize.X)
		v = 1 - ratio(input.Position.Y, square.AbsolutePosition.Y, square.AbsoluteSize.Y)
		push()
	end
	local function pickHue(input)
		h = ratio(input.Position.Y, hue.AbsolutePosition.Y, hue.AbsoluteSize.Y)
		push()
	end
	window:drag(hitbox(square, 35), pickSquare, pickSquare)
	window:drag(hitbox(hue, 35), pickHue, pickHue)

	window:connect(hex.FocusLost, function()
		local r, g, b = string.match(hex.Text, "^#?(%x%x)(%x%x)(%x%x)$")
		if r then
			element:set(Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)))
		else
			draw()
		end
	end)

	table.insert(window.popups, { holder = popup, close = function() popup.Visible = false end })
	window:connect(hitbox(row).MouseButton1Click, function()
		window:closepopups(popup)
		popup.Visible = not popup.Visible
	end)
	return element
end

function Library:saveconfig()
	local data = {}
	for pointer, element in pairs(self.flags) do
		local value = element.value
		if typeof(value) == "Color3" then
			value = { color = { value.R, value.G, value.B } }
		end
		data[pointer] = value
	end
	return HttpService:JSONEncode(data)
end

function Library:loadconfig(json)
	local ok, data = pcall(function() return HttpService:JSONDecode(json) end)
	if not ok or type(data) ~= "table" then return false end
	for pointer, value in pairs(data) do
		local element = self.flags[pointer]
		if element then
			if type(value) == "table" and value.color then
				value = Color3.new(value.color[1], value.color[2], value.color[3])
			end
			element:set(value)
		end
	end
	return true
end

local function memory()
	local files = {}
	return {
		list = function()
			local names = {}
			for name in pairs(files) do table.insert(names, name) end
			table.sort(names)
			return names
		end,
		read = function(name) return files[name] end,
		write = function(name, data) files[name] = data end,
		delete = function(name) files[name] = nil end,
	}
end

function Section:configloader()
	local window = self.window
	local storage = window.storage or memory()
	local typed = self:textbox({ name = "config name", placeholder = "Name" })
	local holder = self:row(36)
	local picker

	local function refresh(select)
		if picker then picker:Destroy() end
		picker = frame(holder, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0) })
		local scratch = setmetatable({ window = window, content = picker, count = 0 }, Section)
		local names = storage.list()
		local chosen = select or names[1] or "none"
		refresh_value = scratch:dropdown({ name = "saved configs", options = names, def = chosen })
	end
	refresh()

	local function chosen()
		local name = refresh_value.value
		if table.find(storage.list(), name) then return name end
		window:notify({ description = "No config selected" })
		return nil
	end

	self:button({ name = "Create", callback = function()
		local name = typed.value
		if #name < 1 then
			window:notify({ description = "Type a config name first" })
			return
		end
		storage.write(name, window:saveconfig())
		refresh(name)
	end })
	self:button({ name = "Save", callback = function()
		local name = chosen()
		if name then storage.write(name, window:saveconfig()) end
	end })
	self:button({ name = "Load", callback = function()
		local name = chosen()
		if name then window:loadconfig(storage.read(name)) end
	end })
	self:button({ name = "Delete", callback = function()
		local name = chosen()
		if name then
			storage.delete(name)
			refresh()
		end
	end })
end

return Library
