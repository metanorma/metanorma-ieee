class Html2Doc
  class Ieee_Wp < ::Html2Doc
    def list2para(list)
      list.name == "ol" and return super
      return if list.xpath("./li").empty?

      list.xpath("./li/p").each do |p|
        p["class"] ||= "BulletedList"
      end
      list.xpath("./li").each do |l|
        style = attribute_value(l, "style")
        klass = attribute_value(l, "class")
        child = l.element_children.first
        child_style = child && attribute_value(child, "style")
        l.name = "p"
        l["class"] = klass || "BulletedList"
        child&.name == "p" or next
        l["style"] = "#{style}#{child_style&.sub(/mso-list[^;]+;/, '')}"
        child.replace(child.children)
      end
      list.replace(list.children)
    end
  end
end
