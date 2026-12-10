local L=require('../src/first/FrontendLayout')
for _,size in ipairs({{320,568},{390,780},{401,777},{640,320},{749,303},{749,361},{874,402},{1251,433},{1280,720},{1920,1080}}) do
 local w,h=size[1],size[2];local l=L.calculate(w,h)
 local names={'play','race','garage','controls','settings'}
 for _,name in ipairs(names) do
  local r=l[name]
  assert(r[1]>=0 and r[2]>=0 and r[1]+r[3]<=w and r[2]+r[4]<=h,'outside viewport: '..name)
  assert(r[3]>=44 and r[4]>=44,'undersized target: '..name)
 end
 for i=1,#names do for j=i+1,#names do
  local a,b=l[names[i]],l[names[j]]
  assert(not(a[1]<b[1]+b[3] and a[1]+a[3]>b[1] and a[2]<b[2]+b[4] and a[2]+a[4]>b[2]),'overlap')
 end end
 local r=l.continue;assert(r[2]+r[4]<=h and r[4]>=44)
end
print('10 viewport layouts: button bounds, size and overlap pass')
