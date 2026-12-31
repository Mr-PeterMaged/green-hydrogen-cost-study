function w = coarsen(w,n)
%COARSEN  Average weather and price over n hours, for faster sizing.
for f = {'pv','wind','price','T'}, w.(f{1}) = mean(reshape(w.(f{1}),n,[]),1)'; end
end
