
// Compiled together with Node.java. The socket accepts only the operations below.
// Neither raw channel commitments nor payment preimages may leave the node.
class Control extends Node {
    static final String secret=env("DASHBOARD_PASSWORD");
    static final String pub="0[23][a-f0-9]{64}", hash="[0-9a-f]{64}";
    static final Map<String,String> prefixes=Map.of("mainnet","lnbc","signet","lntbs","testnet4","lntb","regtest","lnbcrt");
    static final String uncertain="Result uncertain. Check your node and payment history before taking any further action. Do not retry automatically.";
    static final Map<String,Review> pending=new HashMap<>();
    static final Map<String,Long> submitted=new HashMap<>();
    static long retryAt=0;
    static int errors=0;
    record Review(String action,Map<String,String> args,String key,long until) {}

    static JsonNode history() throws Exception {
        var ret=json.createArrayNode();
        var rows=call("audit",Map.of("count","20"));
        check(rows.path("sent").isArray() && rows.path("received").isArray(),"History unavailable");
        for(var s:rows.get("sent")) {
            ret.addObject().put("direction","Sent").put("hash",s.path("paymentHash").asText())
                .put("msat",s.path("recipientAmount").asLong()).put("fee",s.path("fees").asLong())
                .put("time",s.at("/settledAt/unix").asLong());
        }
        for(var r:rows.get("received")) {
            long sum=0,last=0;
            for(var p:r.path("parts")) {
                sum+=p.path("amount").asLong();
                last=Math.max(last,p.at("/receivedAt/unix").asLong());
            }
            ret.addObject().put("direction","Received").put("hash",r.path("paymentHash").asText())
                .put("msat",sum).put("time",last);
        }
        return ret;
    }
    static String field(JsonNode input,String name,String pattern) throws Hold {
        String s=input.path(name).asText("").trim();
        check(s.matches(pattern),"Check the "+name+" field.");
        return s;
    }
    static long number(JsonNode input,String key,long min,long max) throws Hold {
        long n=Long.parseLong(field(input,key,"[0-9]{1,14}"));
        check(n>=min && n<=max,"The "+key+" value must be between "+min+" and "+max+".");
        return n;
    }
    static String sat(long msat) {
        return java.math.BigDecimal.valueOf(msat,3).stripTrailingZeros().toPlainString()+" sat";
    }
    static void payable(String paymentHash) throws Exception {
        check(paymentHash.matches(hash),"Invalid payment hash.");
        var sent=call("getsentinfo",Map.of("paymentHash",paymentHash));
        check(sent.isArray(),"Cannot check payment status.");
        for(var item:sent) {
            check("failed".equals(item.at("/status/type").asText()),"This invoice is already paid or has a pending payment.");
        }
        check(!Files.exists(live.resolve("payments/"+paymentHash)),"Payment outcome is uncertain. Check the payment hash in Eclair before proceeding.");
    }
    static void connected(String peer) throws Exception {
        for(var item:api("peers")) if(item.path("nodeId").asText().equals(peer) &&
            "CONNECTED".equals(item.path("state").asText())) return;
        throw new Hold("Connect to the peer first.");
    }
    static JsonNode channel(String id) throws Exception {
        for(var item:api("channels")) if(id.equals(item.path("channelId").asText()) &&
            "NORMAL".equals(item.path("state").asText())) return item;
        throw new Hold("Select an active channel.");
    }
    static void validAddress(String uri) throws Exception {
        var parts=uri.substring(uri.indexOf('@')+1).split(":");
        check(parts.length==2 && Integer.parseInt(parts[1])<=65535,"Invalid peer port.");
        if(parts[0].matches("[a-z2-7]{56}\\.onion")) {
            check(!regtest,"Only IPv4 addresses are supported on regtest.");
            return;
        }
        check(parts[0].matches("([0-9]{1,3}\\.){3}[0-9]{1,3}"),"Use a public IPv4 or Tor v3 address.");
        InetAddress ip;
        try { ip=InetAddress.getByName(parts[0]); } catch(Exception e) { throw new Hold("Invalid IPv4 address."); }
        check(parts[0].equals(ip.getHostAddress()) && !ip.isAnyLocalAddress() && !ip.isLinkLocalAddress() &&
            !ip.isMulticastAddress() && (regtest ? ip.isLoopbackAddress() || ip.isSiteLocalAddress() :
            !ip.isLoopbackAddress() && !ip.isSiteLocalAddress() && !parts[0].matches("(0|100\\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])|2(4[0-9]|5[0-5]))\\..*")),
            "Use a public IPv4 or Tor v3 address, or a local test peer on regtest.");
    }
    static ObjectNode preview(JsonNode input) throws Exception {
        var action=field(input,"action","pay|open|close|connect|fees");
        var args=new HashMap<String,String>();
        var output=json.createObjectNode();
        var details=output.putObject("details").put("Network",chain);
        String key;
        long until=now()+120;
        switch(action) {
            case "pay" -> {
                var invoice=field(input,"invoice","(?i)(lightning:)?ln[a-z0-9]{80,6800}").replaceFirst("(?i)^lightning:","");
                check(invoice.equals(invoice.toLowerCase(Locale.ROOT)) || invoice.equals(invoice.toUpperCase(Locale.ROOT)),"Mixed-case invoice.");
                invoice=invoice.toLowerCase(Locale.ROOT);
                args.put("invoice",invoice);
                JsonNode p;
                try { p=call("parseinvoice",args); } catch(Exception ex) { throw new Hold("Enter a valid BOLT11 invoice."); }
                check(prefixes.get(chain).equals(p.path("prefix").asText()),"This invoice is for another network.");
                String peer=p.path("nodeId").asText();
                check(peer.matches(pub) && !peer.equals(api("getinfo").path("nodeId").asText()),"Cannot pay your own invoice.");
                key=p.path("paymentHash").asText();
                var expires=p.path("timestamp").asLong()+p.path("expiry").asLong(3600);
                until=Math.min(until,expires);
                check(until>now(),"This invoice has expired.");
                payable(key);
                long amount=p.path("amount").asLong();
                if(amount==0) {
                    check(!input.path("amount").asText().isBlank(),"This invoice needs an amount in sat.");
                    amount=number(input,"amount",1,1000000000)*1000;
                    args.put("amountMsat",""+amount);
                } else check(input.path("amount").asText().isBlank(),"Leave the optional amount empty for a fixed invoice.");
                check(amount>0 && amount<=1000000000000L,"Unsupported invoice amount.");
                long fee=number(input,"fee",0,1000000);
                args.put("maxFeeFlatSat",""+fee);
                args.put("maxFeePct","0");
                args.put("blocking","true");
                details.put("Amount",sat(amount)).put("Maximum routing fee",fee+" sat").put("Maximum total",sat(amount+fee*1000))
                    .put("Description",p.path("description").asText("No description").replaceAll("[\\p{Cc}\\p{Cf}]"," "))
                    .put("Recipient",peer).put("Payment hash",key).put("Expires",Instant.ofEpochSecond(expires).toString());
            }
            case "connect" -> {
                var uri=field(input,"uri",pub+"@[a-z0-9.]{3,63}:[1-9][0-9]{0,4}");
                validAddress(uri);
                key=uri;
                args.put("uri",uri);
                details.put("Peer address",uri);
            }
            case "open" -> {
                String peer=field(input,"peer",pub);
                connected(peer);
                long amount=number(input,"capacity",20000,100000000);
                long rate=number(input,"rate",1,1000), budget=number(input,"budget",1,1000000);
                check(api("onchainbalance").path("confirmed").asLong()>=amount+budget,"Insufficient confirmed balance including the funding budget.");
                boolean announce=input.path("announce").asBoolean(false);
                key="open-"+peer;
                args.put("nodeId",peer);
                args.put("fundingSatoshis",""+amount);
                args.put("fundingFeerateSatByte",""+rate);
                args.put("fundingFeeBudgetSatoshis",""+budget);
                args.put("announceChannel",""+announce);
                details.put("Peer",peer).put("Capacity",amount+" sat").put("Funding rate",rate+" sat/vB")
                    .put("Fee budget",budget+" sat").put("Visibility",announce?"Public":"Private");
            }
            case "close" -> {
                var id=field(input,"channel",hash);
                var c=channel(id);
                long rate=number(input,"rate",1,1000);
                key=id;
                args.put("channelId",id);
                args.put("preferredFeerateSatByte",""+rate);
                args.put("minFeerateSatByte","1");
                args.put("maxFeerateSatByte",""+rate);
                details.put("Channel",id).put("Peer",c.path("nodeId").asText()).put("Maximum rate",rate+" sat/vB")
                    .put("Destination","Your Eclair wallet");
            }
            case "fees" -> {
                String peer=field(input,"peer",pub);
                connected(peer);
                long base=number(input,"base",0,10000000), ppm=number(input,"ppm",0,1000000);
                key="fees-"+peer;
                args.put("nodeId",peer);
                args.put("feeBaseMsat",""+base);
                args.put("feeProportionalMillionths",""+ppm);
                details.put("All channels to",peer).put("Base fee",base+" msat").put("Proportional fee",ppm+" ppm");
            }
            default -> throw new Hold("Unsupported action.");
        }
        pending.values().removeIf(r -> r.until<=now() || r.key.equals(key));
        submitted.values().removeIf(t -> t<=now());
        check(!submitted.containsKey(key),"A recent request is still settling. Check your node first.");
        check(pending.size()<24,"Too many reviews. Try again in two minutes.");
        String token=HexFormat.of().formatHex(entropy());
        pending.put(token,new Review(action,args,key,until));
        return output.put("token",token).put("until",until);
    }
    static ObjectNode confirm(JsonNode input) throws Exception {
        check(retryAt<=now(),"Too many incorrect passwords. Wait before trying again.");
        var review=pending.remove(field(input,"token",hash));
        check(review!=null && review.until>now(),"Review expired or used. Review this action again.");
        if(!MessageDigest.isEqual(secret.getBytes(UTF_8),input.path("password").asText("").getBytes(UTF_8))) {
            retryAt=now()+Math.min(60,1L<<Math.min(6,errors++));
            throw new Hold("Incorrect app password. Review the action again.");
        }
        errors=0;
        var args=review.args;
        var result=json.createObjectNode();
        if(review.action.equals("open")) {
            connected(args.get("nodeId"));
            check(api("onchainbalance").path("confirmed").asLong()>=Long.parseLong(args.get("fundingSatoshis"))+
                Long.parseLong(args.get("fundingFeeBudgetSatoshis")),"Confirmed balance changed. Review again.");
        }
        if(review.action.equals("close")) channel(review.key);
        if(review.action.equals("pay")) {
            payable(review.key);
            check(now()<review.until,"Invoice or review expired.");
            // A crash or timeout is not proof of failure. Leave the marker in place for ambiguous results.
            Path dir=Files.createDirectories(live.resolve("payments"));
            Path guard=Files.createFile(dir.resolve(review.key));
            var answer=call("payinvoice",args);
            var outcome=answer.path("type").asText();
            check(outcome.equals("payment-sent") || outcome.equals("payment-failed"),uncertain);
            Files.delete(guard);
            check(outcome.equals("payment-sent"),"Payment failed. Check outbound liquidity, the route and the fee limit.");
            return result.put("message","Payment sent. Routing fee "+sat(answer.path("fees").asLong())+".");
        }
        submitted.put(review.key,now()+("open".equals(review.action)?120:10));
        switch(review.action) {
            case "connect" -> {
                call("connect",args);
                connected(args.get("uri").substring(0,66));
                result.put("message","Peer connected.");
            }
            case "open" -> {
                var answer=call("open",args);
                check(answer.asText().toLowerCase(Locale.ROOT).startsWith("created channel"),uncertain);
                result.put("message","Channel created. Waiting for block confirmations.");
            }
            case "close" -> {
                var answer=call("close",args);
                check(answer.path(review.key).asText().equals("closed channel "+review.key),uncertain);
                result.put("message","Cooperative close requested. Check the channel state.");
            }
            case "fees" -> {
                var answer=call("updaterelayfee",args);
                check(answer.isObject() && !answer.isEmpty(),"Check the new fees on your channels.");
                for(var item:answer) check("ok".equalsIgnoreCase(item.asText()),"Check each channel. Some fees may not have changed.");
                result.put("message","Relay fees updated.");
            }
            default -> throw new Hold("Unsupported operation.");
        }
        return result;
    }
    static ObjectNode process(JsonNode q) throws Exception {
        check(onlineAt>0 && now()-onlineAt<35,"Wait for the node to come online.");
        return switch(q.path("op").asText()) {
            case "preview" -> preview(q);
            case "confirm" -> confirm(q);
            case "invoice" -> {
                String description=field(q,"description","[^\\p{Cc}\\p{Cf}]{1,150}");
                long msat=number(q,"amount",1,1000000000)*1000;
                long expiry=number(q,"expiry",60,86400);
                var args=new HashMap<>(Map.of("description",description,"amountMsat",""+msat,"expireIn",""+expiry));
                if(q.path("hints").asBoolean()) {
                    var hints=new ArrayList<String>();
                    for(var channel:api("channels")) {
                        if(channel.at("/data/channelUpdate/channelFlags/isEnabled").asBoolean(true) &&
                           channel.path("state").asText().equals("NORMAL") && channel.path("channelId").asText().matches(hash))
                            hints.add(channel.path("channelId").asText());
                    }
                    check(!hints.isEmpty() && hints.size()<=8,"Use automatic routing or select fewer channels in the terminal.");
                    args.put("privateChannelIds",String.join(",",hints));
                }
                var invoice=call("createinvoice",args);
                yield json.createObjectNode().put("value",invoice.path("serialized").asText())
                    .put("hash",invoice.path("paymentHash").asText()).put("until",invoice.path("timestamp").asLong()+expiry);
            }
            case "received" -> {
                var item=call("getreceivedinfo",Map.of("paymentHash",field(q,"hash",hash)));
                yield json.createObjectNode().put("state",item.at("/status/type").asText("pending"))
                    .put("msat",item.at("/status/amount").asLong());
            }
            case "address" -> {
                var address=api("getnewaddress").asText();
                check(address.matches("(bcrt|bc|tb)1[a-z0-9]{20,88}"),"Unexpected address format.");
                yield json.createObjectNode().put("value",address);
            }
            default -> throw new Hold("Unknown operation.");
        };
    }
    static void serve(SocketChannel client) throws Exception {
        var in=new DataInputStream(Channels.newInputStream(client));
        int size=in.readInt();
        if(size<2 || size>12000) return;
        var q=json.readTree(in.readNBytes(size));
        ObjectNode response;
        try { response=process(q); }
        catch(Hold e) { response=json.createObjectNode().put("error",e.getMessage()); }
        catch(Exception ex) {
            response=json.createObjectNode().put("error",q.path("op").asText().equals("confirm")?
                uncertain:"Eclair could not process this request. Check the inputs and node status.");
        }
        Channels.newOutputStream(client).write(json.writeValueAsBytes(response));
    }
    static void start() throws Exception {
        var path=view.resolve("control.sock");
        Files.deleteIfExists(path);
        var socket=ServerSocketChannel.open(StandardProtocolFamily.UNIX);
        socket.bind(UnixDomainSocketAddress.of(path),8);
        Thread.ofPlatform().daemon().name("control").start(()->{
            // Serial processing makes the review, replay and balance checks atomic across browsers.
            while(socket.isOpen()) {
                try(var client=socket.accept()) {
                    var timeout=Thread.startVirtualThread(()->{
                        try { Thread.sleep(80000); client.close(); } catch(Exception ignored) {}
                    });
                    try { serve(client); } finally { timeout.interrupt(); }
                } catch(Exception ignored) { /* closed or malformed frame */ }
            }
        });
    }
}
