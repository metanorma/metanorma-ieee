class Html2Doc
  class Ieee_Wp < ::Html2Doc
    def list2para(list)
      list.name == "ol" and return super
      return if list.xpath("./li").empty?

      list.xpath("./li/p").each do |p|
        p["class"] ||= "BulletedList"
      end
      list.xpath("./li").each do |l|
        l.name = "p"
        l["class"] ||= "BulletedList"
        child = l.element_children.first
        next unless child&.name == "p"

        l["style"] ||= ""
        l["style"] += child["style"]&.sub(/mso-list[^;]+;/, "") || ""
        child.replace(child.children)
      end
      list.replace(list.children)
    end
  end
end
