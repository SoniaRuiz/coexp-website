library(CoExpNets)
library(CoExpROSMAP)
library(CoExpGTEx)
library(CoExp10UKBEC)
library(CoExpGTExV7)
CoExpROSMAP::initDb(mandatory=T)
CoExpGTEx::initDb(mandatory=T)
CoExp10UKBEC::initDb(mandatory=T)
CoExpGTExV7::initDb(mandatory=T)
CoExpNABEC::initDb(mandatory=T)

#* @param msg The message to echo
#* @post /helloworld
helloworld <- function(msg="",msg2=""){
  print(paste0("Hi '", msg, "'! '", msg2, "'"))
}

#' @get /getNetworkCategories
#' @post /getNetworkCategories
#' @json
coexp_api.getNetworkCategories = function(){
  print("getNetworkCategories() requested!")
  getNetworkCategories()
}


#' @get /getAvailableNetworks
#' @post /getAvailableNetworks
#' @json
coexp_api.getAvailableNetworks = function(category){
  print(paste0("getAvailableNetworks() requested! - ", category))
  getAvailableNetworks(category=category)
}


#' @get /getModulesFromTissue
#' @post /getModulesFromTissue
coexp_api.getModulesFromTissue = function (tissue="SNIG",which.one="rnaseq",in.cluster=F){
  print(paste0("getModulesFromTissue() requested! - ", which.one, " - ", tissue, " - ", in.cluster))
  getModulesFromTissue(tissue=tissue,which.one=which.one,in.cluster=in.cluster)
}


#' @get /getGOFromTissue
#' @post /getGOFromTissue
#' @json
coexp_api.getGOFromTissue = function(tissue="SNIG",which.one="rnaseq",module=NULL){
  print(paste0("getGOFromTissue() requested! - ", which.one, " - ", tissue, " - ", module))
  getGOFromTissue(tissue=tissue,which.one=which.one,module=module)
}


#' @get /getCellTypeFromTissue
#' @post /getCellTypeFromTissue
coexp_api.getCellTypeFromTissue = function (tissue = "SNIG", which.one = "rnaseq", module = NULL){
  print(paste0("getCellTypeFromTissue() requested! - ", which.one, " - ", tissue, " - ", module))
  getCellTypeFromTissue(tissue=tissue,which.one=which.one,module=module)
}

#' @get /getMM
#' @post /getMM
coexp_api.getMM = function (tissue = "SNIG", which.one = "rnaseq", module = NULL){
  print(paste0("getMM() requested! - ", which.one, " - ", tissue, " - ", module))
  getMM(which.one=which.one,tissue=tissue, genes=getGenesFromModule(tissue=tissue,which.one=which.one,module=module))
}




#/************************************************************************************/
#/******************************** POST METHODS **************************************/
#/************************************************************************************/

#' @post /getModuleTOMGenes
#' @json
coexp_api.getModuleTOMGenes = function(tissue, which.one, module){
  print(paste0("getModuleTOMGenes() requested! - ", which.one, " - ", tissue, " - ", module))

  tom = getModuleTOM(tissue=tissue, which.one=which.one, module=module,
                     out.path="/home_2/gsit/RLibrary/CoExpToms/")
  if(is.null(tom)) return(tom)

  adjs = order(apply(tom,2,sum),decreasing=T)
  CoExpNets::fromAny2GeneName(colnames(tom)[adjs])
}

#' @post /getModuleTOMGraph
#' @json
coexp_api.getModuleTOMGraph = function(tissue, which.one, module, topgenes){
  print(paste0("getModuleTOMGraph() requested! - ", which.one, " - ", tissue, " - ", module, " - ", topgenes))

  tom = getModuleTOM(tissue=tissue, which.one=which.one, module=module,
                     out.path="/home_2/gsit/RLibrary/CoExpToms/")
  if(is.null(tom)) return(tom)

  topgenes = min(as.integer(topgenes) + 1, ncol(tom))
  adjs = order(apply(tom,2,sum),decreasing=T)[1:topgenes]
  tom = tom[adjs,adjs,drop=F]
  colnames(tom) = CoExpNets::fromAny2GeneName(colnames(tom))
  rownames(tom) = colnames(tom)
  cbind(Gene=rownames(tom),tom)
}

#' @post /reportOnGenes
#' @json
coexp_api.reportOnGenes = function(tissue, genes, silent = F, which.one = "signedrnaseq", alt.probes = NULL, ens.correction = NULL, gwases = NULL){
  print(paste0("reportOnGenes() requested! - ", which.one, " - ", tissue, " - ", genes))

  if(grepl(", ", genes)){
        genes <- unlist(strsplit(genes, split=", ")[[1]])
  }else if(grepl(",", genes)){
        genes <- unlist(strsplit(genes, split=",")[[1]])
  }else if(grepl(" ", genes)){
        genes <- unlist(strsplit(genes, split=" ")[[1]])
  }
  else
        genes <- c(genes)
  print(genes)

  reportOnGenes(tissue = tissue, genes = genes, silent = silent, which.one = which.one, alt.probes = alt.probes, ens.correction = ens.correction, gwases = gwases)
}

#' @post /reportOnGenesMultipleTissue
#' @json
coexp_api.reportOnGenesMultipleTissue = function(tissues,genes,silent=F,which.one="signedrnaseq",alt.probes=NULL,out.file=NULL,gwases=NULL){
  print(paste0("reportOnGenesMultipleTissue() requested! - ", which.one, " - ", tissues, " - ", genes))

  if(grepl(", ", genes))
  {
        genes <- unlist(strsplit(genes, split=", ")[[1]])
  }
  else if(grepl(",", genes))
  {
        genes <- unlist(strsplit(genes, split=",")[[1]])
  }
  else if(grepl(" ", genes))
  {
        genes <- unlist(strsplit(genes, split=" ")[[1]])
  }
  else
        genes <- c(genes)

  print(genes)

  if(grepl(",", tissues))
  {
        tissues <- unlist(strsplit(tissues, split=",")[[1]])
  }
  else if(grepl(" ", tissues))
  {
        tissues <- unlist(strsplit(tissues, split=" ")[[1]])
  }
  else
        tissues <- c(tissues)

  print(tissues)

  reportOnGenesMultipleTissue(tissues=tissues,genes=genes,silent=silent,which.one=which.one,alt.probes=alt.probes,out.file=out.file,gwases=gwases)

}


#' @post /globalReportOnGenes
#' @json
coexp_api.globalReportOnGenes = function(categories,tissues,genes){
  print(paste0("globalReportOnGenes() requested! - ", categories, " - ", tissues, " - ", genes))

  if(grepl(", ", genes))
  {
        genes <- unlist(strsplit(genes, split=", ")[[1]])
  }
  else if(grepl(",", genes))
  {
        genes <- unlist(strsplit(genes, split=",")[[1]])
  }
  else if(grepl(" ", genes))
  {
        genes <- unlist(strsplit(genes, split=" ")[[1]])
  }
  else
        genes <- c(genes)

  print(genes)

  if(grepl(",", tissues))
  {
        tissues <- unlist(strsplit(tissues, split=",")[[1]])
  }
  else if(grepl(" ", tissues))
  {
        tissues <- unlist(strsplit(tissues, split=" ")[[1]])
  }
  else
        tissues <- c(tissues)
  print(tissues)

  if(grepl(",", categories))
  {
        categories <- unlist(strsplit(categories, split=",")[[1]])
  }
  else if(grepl(" ", categories))
  {
        categories <- unlist(strsplit(categories, split=" ")[[1]])
  }
  else
        categories <- c(categories)

  print(categories)

  globalReportOnGenes(tissues=tissues,categories=categories,genes=genes)

}
