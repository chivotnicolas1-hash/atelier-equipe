import type{ReactNode}from'react';
export default function OrderLine133({product,quantity,comment}:{product:ReactNode,quantity:number,comment?:string|null}){
 return <><div className="order-line-main133">{product}{comment?.trim()&&<aside className="order-line-comment133"><span>Commentaire</span><p>{comment}</p></aside>}</div><strong className="order-line-quantity134">× {quantity}</strong></>;
}
