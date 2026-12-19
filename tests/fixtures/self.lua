local obj = {v = 42, get = function(self) return self.v end}
print(obj:get())
