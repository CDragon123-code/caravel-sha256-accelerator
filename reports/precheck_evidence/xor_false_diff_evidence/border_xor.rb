# Pure-geometry border XOR: user GDS vs golden GDS (no magic involved)
la = RBA::Layout::new; la.read($a)
lb = RBA::Layout::new; lb.read($b)
ta = la.top_cell; tb = lb.top_cell
dbu = la.dbu
# border region = die area (0,0)-(2920,3520) expanded context minus core (erase 2920x3520 interior):
# frame band: everything outside core minus nothing -> use NOT of core box
core = RBA::Region::new(RBA::Box::new(0/dbu, 0/dbu, 2920/dbu, 3520/dbu))
frame = RBA::Region::new(RBA::Box::new(-44/dbu, -39/dbu, 2964/dbu, 3558/dbu)) - core
[[69,20],[70,20],[71,20],[72,20],[71,44],[81,14]].each do |l,d|
  ia = la.find_layer(l,d); ib = lb.find_layer(l,d)
  ra = RBA::Region::new; rb = RBA::Region::new
  if ia
    it = ta.begin_shapes_rec(ia)
    while !it.at_end; s=it.shape; ra.insert(s.polygon) if s.is_polygon?||s.is_box?; it.next; end
  end
  if ib
    it = tb.begin_shapes_rec(ib)
    while !it.at_end; s=it.shape; rb.insert(s.polygon) if s.is_polygon?||s.is_box?; it.next; end
  end
  ra.merge; rb.merge
  fa = (ra & frame).merged; fb = (rb & frame).merged
  diff = (fa ^ fb).merged
  next if diff.count == 0
  puts "L#{l}/#{d}: frame-diff polys=#{diff.count} area=%.1f" % (diff.area*dbu*dbu)
  n=0
  diff.each do |p|
    b2=p.bbox
    puts "  (%.2f,%.2f)-(%.2f,%.2f) A=%.2f" % [b2.left*dbu,b2.bottom*dbu,b2.right*dbu,b2.top*dbu,p.area*dbu*dbu]
    n+=1; break if n>=4
  end
end
