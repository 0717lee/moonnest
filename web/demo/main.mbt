///|
#cfg(target="js")
extern "js" fn install_nest(callback : (String) -> String) -> Unit = "(f) => { globalThis.moonnestNest = f; }"

///|
#cfg(target="js")
extern "js" fn install_nfp(callback : (String) -> String) -> Unit = "(f) => { globalThis.moonnestNfp = f; }"

///|
#cfg(target="js")
extern "js" fn install_inspect(callback : (String) -> String) -> Unit = "(f) => { globalThis.moonnestInspect = f; }"

///|
#cfg(target="js")
fn main {
  install_nest(nest_safe)
  install_nfp(nfp_safe)
  install_inspect(inspect_safe)
}

///|
#cfg(target="js")
fn nest_safe(input : String) -> String {
  nest(input) catch {
    error => Json({ "error": Json(error.to_string()) }).stringify()
  }
}

///|
#cfg(target="js")
fn nfp_safe(input : String) -> String {
  nfp(input) catch {
    error => Json({ "error": Json(error.to_string()) }).stringify()
  }
}

///|
#cfg(target="js")
fn inspect_safe(input : String) -> String {
  inspect(input) catch {
    error => Json({ "error": Json(error.to_string()) }).stringify()
  }
}

///|
pub fn nest(input : String) -> String raise {
  @web.nest_json(input)
}

///|
pub fn nfp(input : String) -> String raise {
  @web.nfp_regions_json(input)
}

///|
pub fn inspect(input : String) -> String raise {
  @web.inspect_json(input)
}
