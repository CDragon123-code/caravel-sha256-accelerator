layout = RBA::Layout::new
layout.read($gds)
top = layout.top_cell
# met4 = 71/20, met5 = 72/20: collect core-ring geometry (perimeter bands)
[ [71,20,"met4"], [72,20,"met5"] ].each do |l,d,n|
  li = layout.find_layer(l,d)
  next if li.nil?
  iter = top.begin_shapes_rec(li)
  reg = RBA::Region::new
  while !iter.at_end
    s = iter.shape
    reg.insert(s.polygon) if s.is_polygon? || s.is_box?
    iter.next
  end
  reg.merge
  puts "#{n} (#{l}/#{d}): #{reg.count} polys, bbox=#{reg.bbox.to_s}"
  # print narrow vertical bars (ring left/right sides) x-centers
  cnt = 0
  reg.each do |p|
    b = p.bbox
    w = (b.right-b.left)*layout.dbu; h = (b.top-b.bottom)*layout.dbu
    if w < 5 && h > 3000
      puts "  vbar x=[%.2f,%.2f] w=%.2f y=[%.2f,%.2f]" % [b.left*layout.dbu, b.right*layout.dbu, w, b.bottom*layout.dbu, b.top*layout.dbu]
      cnt += 1
      break if cnt >= 6
    end
  end
end
