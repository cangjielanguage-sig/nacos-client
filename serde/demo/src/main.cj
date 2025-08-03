package derivedemo
import derive.serify.*
import derive.utils.*
@JsonSerify
public class ProductTag {
    public var name: String = ""
    public var color: String = ""
}

@JsonSerify
public class Product {
    public var name: String = ""
    @Attr[rename="sku_id"]
    public var skuId: String = ""
    public var image: String = ""
    public var price: String = ""
    @Attr[rename="vip_price"]
    public var vipPrice: String = ""
    public var mark: Int64 = 0
    public var tags: Array<ProductTag> = []
}

@JsonSerify
public class SerifyDemo {
    public var name: String = ""
    @Attr[rename="sku_id"]
    public var skuId: String = ""
    public var image: String = ""
    public var price: String = ""
    @Attr[rename="vip_price"]
    public var vipPrice: String = ""
    public var mark: Int64 = 0
    public var tags: Array<ProductTag> = []
}

main() {
    let product = Product(
        name: "productA",
        skuId: "123456",
        image: "https://www.baidu.com",
        price: "1234",
        vipPrice: "1000",
        mark: 1234,
        tags: [
            ProductTag(
                name: "智能手表",
                color: "#70AD47"
            ),
            ProductTag(
                name: "数码产品",
                color: "#4472C4"
            )
        ]
    )
    let jsonValue = jsonSerializeToString(product)
    println("jsonValue=${jsonValue}")
    // jsonValue={"name":"productA","sku_id":"123456","image":"https://www.baidu.com","price":"1234","vip_price":"1000","mark":1234,"tags":[{"name":"智能手表","color":"#70AD47"},{"name":"数码产品","color":"#4472C4"}]}

    var recovered = jsonDeserialize<Product>(jsonValue)
    recovered.name = "recoveredProduct"
    let recoveredJsonValue = jsonSerializeToString(recovered)
    println("recoveredJsonValue=${recoveredJsonValue}")
    // recoveredJsonValue={"name":"recoveredProduct","sku_id":"123456","image":"https://www.baidu.com","price":"1234","vip_price":"1000","mark":1234,"tags":[{"name":"智能手表","color":"#70AD47"},{"name":"数码产品","color":"#4472C4"}]}


    let serifyDemo = SerifyDemo(
        name: "productA",
        skuId: "123456",
        image: "https://www.baidu.com",
        price: "1234",
        vipPrice: "1000",
        mark: 1234,
        tags: [
            ProductTag(
                name: "智能手表",
                color: "#70AD47"
            ),
            ProductTag(
                name: "数码产品",
                color: "#4472C4"
            )
        ]
    )
    let serifyDemoJsonValue = jsonSerializeToString(serifyDemo)
    println("serifyDemoJsonValue=${serifyDemoJsonValue}")
    // serifyDemoJsonValue={"name":"productA","sku_id":"123456","image":"https://www.baidu.com","price":"1234","vip_price":"1000","mark":1234,"tags":[{"name":"智能手表","color":"#70AD47"},{"name":"数码产品","color":"#4472C4"}]}

}
